# Qualité et audit d'architecture

Point d'audit du 7 décembre 2026 sur le backend (`server/`), complété par un état des tests de chaque partie.
Les audits de travail qui ont mené à cet état sont dans [audits/](audits/README.md).

## Synthèse

| Principe | Verdict | Ce qui le montre |
|---|---|---|
| Clean Architecture | Conforme | 14 modules × 5 couches ; dépendances vers l'intérieur vérifiées par test ; domaine sans framework |
| Monolithe modulaire | Conforme | Un schéma par module, aucune clé étrangère entre modules, échanges par `Contracts` et événements |
| SOLID | Conforme | Règles mesurées par test (taille des classes et des contrats, un handler par requête) |
| DDD | Conforme | Agrégats avec invariants, objets valeur, événements de domaine, contextes délimités par module |
| CQRS | Conforme | 146 commandes et 116 requêtes séparées ; lectures sans suivi EF |
| Tests | Bon niveau sur l'API et l'app mobile ; faible sur la console | Voir plus bas |

Les 26 règles d'architecture passent sans aucune exception tolérée : la liste des écarts admis est vide dans chaque test.

## Clean Architecture

- Chaque module a `Contracts`, `Domain`, `Application`, `Infrastructure`, `Api` (`Every_module_has_the_five_layers`).
- `Domain` ne référence ni EF Core, ni ASP.NET, ni ses `Contracts` (`Domain_does_not_depend_on_frameworks`,
  `Layers_depend_inwards_only`, `Domain_does_not_name_outer_layers`).
- `Application` ne connaît la base que par un port par module (`IMessagingDb : IModuleDb`), sans `DbContext`
  ni suivi des changements (`Application_does_not_use_ef_change_tracking`).
- La couche `Api` traduit HTTP en commandes et ne lit jamais la base (`Api_does_not_access_the_database`).
- L'heure vient de `TimeProvider`, seule la racine de composition lit l'horloge système.

## SOLID

| Principe | Application concrète |
|---|---|
| Responsabilité unique | Un handler par cas d'usage ; un type par fichier ; 7 dépendances au plus par classe (règle testée) |
| Ouvert / fermé | Stratégies enregistrées par injection : une cible de signalement par classe (`IReportTarget`), exports CSV (`IAdminExport`), sources d'offres d'emploi, envoi push FCM ou Expo selon le jeton |
| Substitution de Liskov | Les implémentations d'un port sont interchangeables : stockage disque ou S3, envoi d'emails Resend, SMTP ou journal, base PostgreSQL de test ou de production |
| Ségrégation des interfaces | Contrats de module découpés par rôle, 6 opérations au plus (`IMemberDirectory`, `IFeedModeration`…) ; capacités séparées (`IHideableTarget`, `IDeletableTarget`, `ISuspendableTarget`) |
| Inversion des dépendances | Application dépend de ports (`IXxxDb`, `IMediaStorage`, `IEmailSender`, `IEventBus`), implémentés dans Infrastructure |

## DDD

- **Contextes délimités** : un module par contexte métier, avec son modèle et son schéma ; aucun partage d'entité.
- **Agrégats** : les règles vivent dans la racine (`Trip.RequestBooking` vérifie la capacité, `Report.Create` refuse
  l'auto-signalement, `AdminUser` protège le dernier SuperAdmin actif). Les ports n'exposent que des racines
  (`Database_ports_only_expose_aggregate_roots`) et aucune collection modifiable (`Domain_entities_do_not_expose_mutable_collections`).
- **Objets valeur** : `Money` (jamais deux devises mélangées), `Weight`, `EmailAddress`, `PhoneNumber`.
- **Événements de domaine** : 30 faits levés par les agrégats, traités dans la transaction de l'agrégat.
- **Concurrence** : jeton `xmin` sur les agrégats modifiés en parallèle (capacité d'un trajet).
- **Couche anti-corruption** : un module ne voit des autres que leurs `Contracts` ; les sources externes
  (offres d'emploi, flux RSS, LLM) sont traduites en Infrastructure.

## Fiabilité des échanges entre modules

- **Outbox transactionnel** : l'événement d'intégration est écrit dans la même transaction que la donnée ;
  un abonné en échec est rejoué avec un délai croissant, visible dans la console au-delà de 10 essais.
- **Publication avant le dernier enregistrement** : vérifiée sur les sources et, en développement et en test,
  à l'exécution (`Outbox:StrictOrdering`).
- **Suppression de compte** : chaque module qui efface des données déclare ses références au membre ;
  une tâche nocturne relance l'effacement des données orphelines.

## Tests

| Partie | Volume | Nature |
|---|---|---|
| API | 235 méthodes de test, environ 240 cas | 80 tests unitaires (domaine, objets valeur, règles), 129 tests d'intégration sur un vrai PostgreSQL et un stockage S3 (Testcontainers), 26 tests d'architecture |
| App Flutter | 197 tests dans 50 fichiers | Entités, cas d'usage, dépôts (mocktail), controllers, redirections du routeur |
| Console React | 4 tests | Fonctions utilitaires seulement |
| CI | à chaque push | Build et tests de chaque partie, `flutter analyze`, oxlint, `tsc`, ansible-lint, `caddy validate`, migrations à jour |

Le dépôt montre une couverture par tests à plusieurs niveaux et des tests écrits pour chaque règle métier du domaine.
La pratique TDD (test écrit avant le code) ne se démontre pas par le code lui-même : la documentation parle donc
de tests automatisés plutôt que de TDD.

## Limites connues

| Sujet | État | Suite prévue |
|---|---|---|
| Repositories et identifiants typés | Les ports `IXxxDb` exposent des `DbSet` de racines (choix de l'[ADR 0001](adr/0001-acces-aux-donnees.md)) | Repository et identifiants typés avec le futur module Wallet |
| Temps réel sur plusieurs instances | Présence SignalR gardée en mémoire : une seule instance de l'API | Backplane Redis avant de passer à plusieurs instances |
| Suppression de compte dans Services et Voyages | Écritures directes hors transaction commune | Rejouée par la tâche des données orphelines ; à passer par `InTransactionAsync` |
| Namespaces | Ne suivent pas encore les sous-dossiers créés par le rangement « un type par fichier » | Alignement en une passe (Rider : *Adjust Namespaces*) |
| Projet de tests de l'API | Fichiers à plat, plusieurs classes par fichier dans quelques tests | Ranger par module |
| Console d'administration | Peu de tests automatisés | Tests des écrans critiques (connexion, modération) |
| Chiffrement des messages | Chiffrement au repos, le serveur détient la clé | Pas de chiffrement de bout en bout (incompatible avec le support et la modération actuels) |
| Code historique | Prototype Avalonia et app Expo encore dans le dépôt | Le prototype sert aux tests de contrat de l'API ; l'app Expo sera retirée après la bascule complète sur Flutter |
