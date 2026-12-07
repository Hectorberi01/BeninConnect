# ADR 0002 — Événements entre modules

Statut : **acceptée** · 03/12/2026 · Suite de l'audit d'architecture (`Audits/audit-architecture-backend.md`, constats T1 et T10)

## Contexte

Les modules se préviennent par des événements d'intégration (`MemberDeleted`, `PostLiked`, `ImagesReleased`…)
publiés **après** `SaveChangesAsync` sur un bus en mémoire qui **ignore les erreurs** des abonnés.
Un abonné en échec ou un redémarrage de l'API entre l'enregistrement et la publication fait perdre l'événement :
un compte supprimé peut laisser ses publications, messages et adhésions dans les autres modules.

Filet posé en phase 0 : la tâche `identity.orphan-member-data` relance `MemberDeleted` chaque nuit pour les
membres absents d'Identity mais encore présents dans un module (`IMemberReferences`). Elle ne couvre que ce cas.

## Décision

1. **Outbox par module.** `IEventBus.PublishAsync` n'appelle plus les abonnés : il ajoute l'événement au DbContext
   du module, et la ligne `<schéma>.outbox_messages` (id, type, contenu JSON, date, tentatives, dernière erreur,
   date de traitement) est écrite **dans le même `SaveChangesAsync`** que l'agrégat. Pas d'agrégat enregistré sans
   son événement, pas d'événement sans agrégat.
2. **Distribution.** Juste après l'enregistrement, l'API distribue les nouveaux messages dans le même processus
   (latence inchangée pour les notifications). Un service de fond reprend toutes les quelques secondes les messages
   non traités (redémarrage, abonné en échec), avec un délai croissant entre les tentatives. Au-delà de 10 tentatives,
   le message reste en échec et apparaît dans la console (page Système ou Tâches planifiées).
3. **Au moins une fois → abonnés idempotents.** Un abonné peut recevoir deux fois le même événement. Il doit soit
   faire une opération naturellement idempotente (« supprimer tout ce qui appartient à X »), soit noter le message
   traité dans `<schéma>.inbox_messages` (id du message, abonné) dans la même transaction que son travail.
4. **Contrats.** Un événement est un `record` immuable dans `Modules/X/Contracts`. Il évolue sans casser :
   ajout de champs optionnels seulement, jamais de suppression ni de renommage.
5. **Ordre.** Aucun ordre garanti entre événements ; un abonné qui en dépend vérifie l'état (dates, existence).
6. **Événements de domaine (ensuite).** Les agrégats pourront lever leurs événements (`PostDeleted`, `BookingAccepted`) ;
   ils seront traduits en événements d'intégration au moment du `SaveChanges`. Un handler ne pourra plus en oublier un.
7. **Réconciliation conservée.** `identity.orphan-member-data` reste en place : elle protège aussi les données
   créées avant l'outbox.
8. **Découpage futur.** Le même outbox alimentera un broker (RabbitMQ, Service Bus) quand un module sortira du monolithe.

## Mise en œuvre (étape 1, 03/12/2026)

- `Shared/Infrastructure/Outbox` : un schéma `outbox` commun (`outbox.messages`) plutôt qu'une table par module,
  car l'émetteur d'un événement n'est pas toujours le module qui le déclare (`ImagesReleased`, `NotificationRequested`).
- `OutboxEventBus.PublishAsync` enregistre le message, le distribue aussitôt dans la requête (comportement inchangé
  pour les notifications), note chaque abonné réussi (`HandledBy`) et programme une reprise pour les autres.
- Tâche `outbox.dispatch` (chaque minute) : reprise après 1, 2, 4… minutes (1 h au plus), 10 essais, un scope par message ;
  purge des messages traités depuis 7 jours.
- **Écart avec la décision 1 (corrigé à l'étape 2)** : les appels existants publient *après* `SaveChangesAsync`, donc l'événement
  est écrit juste après l'agrégat, pas dans la même transaction. Un arrêt brutal entre les deux perd encore l'événement
  (fenêtre de quelques millisecondes au lieu de « toute erreur d'abonné »). Étape 2 : publier avant l'enregistrement
  et écrire l'outbox dans la transaction du module.

## Mise en œuvre (étape 2, 03/12/2026)

- **Lot par cas d'usage** (`IEventBatch`, implémenté par `OutboxBatch`) : ouvert par `ISender` pour la requête la plus externe,
  par `JobRunner` pour une tâche planifiée et par la distribution pour chaque abonné.
- **Lot ouvert** : `PublishAsync` met l'événement en attente. `OutboxInterceptor` (sur tous les DbContexts de module)
  l'écrit dans `outbox.messages` juste avant le commit de la transaction du module, sur la même connexion.
  Commit : l'événement est enregistré avec l'agrégat. Annulation : il repart en attente.
- **Fin du lot** : succès → les événements restants (publiés après le dernier enregistrement ou sans enregistrement)
  sont écrits par l'outbox, puis tout est distribué. Échec → les événements non enregistrés sont abandonnés ;
  ceux déjà enregistrés sont distribués aussitôt, dans un scope neuf (`AbandonAsync`), `outbox.dispatch` reprenant les échecs.
- **Pas de lot** (appel direct hors requête) : écrit et distribué aussitôt, comme à l'étape 1.
- **Module sur une autre base** (`ConnectionStrings:<module>`) : pas de transaction commune, l'événement est écrit à la fin du lot.
- **Règle d'écriture** : publier AVANT le dernier enregistrement (`SaveChangesAsync`, `xxxStore.SaveAsync`). Depuis le 03/12,
  plus aucun appel après (DDD étape 3) ; deux garde-fous :
  - `ArchitectureTests.Events_are_published_before_the_last_save` sur les sources (appels directs) ;
  - `Outbox:StrictOrdering` (développement et tests) : un lot qui a enregistré puis reçoit un événement non suivi d'un autre
    enregistrement lève une exception à sa fin ; en production, avertissement dans le journal. Couvre les appels indirects
    (classes d'aide, rappels, contrats d'autres modules).
- **Écritures directes groupées** (`ExecuteDelete`…) : `IModuleDb.InTransactionAsync` ; les événements publiés avant l'appel
  partent dans sa transaction. Rien à publier dans le travail lui-même (rejoué après une coupure).
- **Compensation d'une requête en échec** (fichier enregistré puis message refusé) : `IEventBus.PublishNowAsync`, écrit et
  distribué aussitôt hors du lot, qui sera abandonné.

## Conséquences

- Plus d'événement perdu ; les erreurs d'abonnés deviennent visibles et rejouées.
- Chaque module gagne deux tables et une migration.
- Les abonnés existants (`MemberCleanup`, notifications) doivent être relus pour l'idempotence avant la bascule.

## Vérification

- `OutboxTests` : un abonné qui échoue une fois est rejoué par `outbox.dispatch`, l'abonné déjà passé ne l'est pas ;
  délais croissants entre les essais ; publication après le dernier enregistrement refusée ; compensation distribuée malgré
  l'échec ; événement écrit avec `InTransactionAsync`.
- `ArchitectureTests.Modules_erasing_member_data_declare_their_member_references` (déjà en place).
