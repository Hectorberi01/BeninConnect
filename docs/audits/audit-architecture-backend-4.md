# Audit d'architecture du backend — n° 4

Date : 03/12/2026. Périmètre : les 14 modules de `server/src/BeninConnect.Api/Modules`, plus `Shared` et `Host`.
Méthode : mesures par script sur les sources (références entre couches, dépendances par classe, `switch`, exceptions métier,
publications après enregistrement, setters), puis lecture de chaque point relevé. Les faux positifs sont écartés en section 6.

État du build au moment de l'audit : 3 erreurs de compilation corrigées le 03/12 (`ProviderSelfSupport`, `PhoneNumber`, `summaries`).
Build et tests **pas encore relancés** : les verdicts ci-dessous supposent que les 21 règles d'architecture passent.

## 1. Synthèse

| Principe | Verdict | En une phrase |
|---|---|---|
| Clean Architecture | **Conforme (14/14)** | Aucune référence vers l'extérieur ; aucun domaine ne voit de Contracts ; Api ne fait que traduire HTTP. |
| SOLID | **Conforme (14/14)** | Dépendances ≤ 7 par classe, contrats ≤ 6 opérations, plus de `switch` sur une cible externe. 3 points à surveiller. |
| DDD | **Conforme (14/14 depuis D1 à D4 ; 4/14 à l'audit)** | Agrégats encapsulés et objets valeur en place ; mais des invariants d'un seul agrégat restent dans les handlers, 23 publications suivent `SaveChangesAsync`, et un seul agrégat lève des événements de domaine. |

**Conclusion : plus de correction de Clean Architecture ni de SOLID à prévoir. La suite est la migration DDD (section 5).**

## 2. Clean Architecture — vérifications

| Vérification | Résultat |
|---|---|
| Couches d'un module : Contracts ← Domain ← Application ← Infrastructure ← Api | 0 référence vers l'extérieur |
| Domain → Contracts du module | 0 (Moderation corrigé, règle durcie) |
| Un module → autre chose que les Contracts d'un autre module | 0 |
| Application → `Shared.Infrastructure`, ASP.NET, HTTP, Npgsql, AWS | 0 |
| Api → base de données (`db.`) | 0 dans les 14 modules |
| Domaine → frameworks | 0 (seul `System.Net.WebUtility` dans `Jobs/Domain/JobText.cs` : décodage HTML, sans réseau) |

Choix assumés, non comptés comme écarts :
- 6 fichiers Contracts utilisent `Shared.Application` pour `IIntegrationEvent` : un événement d'intégration fait partie du contrat publié.
- EF Core dans Application via les ports `IXxxDb` (ADR 0001).
- Les implémentations de contrat en lecture seule sont dans Infrastructure (10 modules), celles qui orchestrent un cas d'usage dans Application (Communities, Feed, Identity) ; la règle `Contract_implementations_in_infrastructure_do_not_orchestrate_use_cases` l'impose.

## 3. SOLID — vérifications

| Principe | Mesure | Résultat |
|---|---|---|
| S | Plus grosse classe d'Application : `FeedModuleService` (125 lignes), puis `IdentityModuleService` (114) | ✔ ; aucune classe « fourre-tout » restante |
| S | Dépendances par classe (hors valeurs) | max 7 ; 8 classes à 7 (`RequestBookingHandler`, `DeliverBookingHandler`, `AcceptBookingHandler`, `CreateServiceRequestHandler`, `StartDirectConversationHandler`, `SendAttachmentHandler`, `JobImporter`, `AdminDashboardHandler`) |
| O | `switch` dans Application : 23, dont 10 sur un filtre de requête (statut, vue, tri, période) | ✔ ; plus aucun `switch` sur une cible d'un autre module |
| L | Tests de type concret sur un port | 0 |
| I | Opérations par contrat de module | ≤ 6 (règle automatique) |
| D | Casts vers un type concret, `new` de client dans Application | 0 |

À surveiller (pas des écarts aujourd'hui) :

| # | Où | Constat | Quand agir |
|---|---|---|---|
| W1 | Services (`ServiceRequests.cs`, `AdminServicesSupport.cs`), Voyages (`Bookings.cs`, `AdminVoyages.cs` ×2) | `switch` sur la cible d'un signalement (profil / offre / avis ; trajet / réservation / avis). Ensemble fermé d'agrégats du même module : une stratégie serait prématurée. | Si une 4ᵉ cible apparaît : même stratégie que Moderation (`IReportTarget`). |
| W2 | 8 classes à 7 dépendances | Au plafond de la règle. | Toute dépendance de plus impose un découpage. |
| W3 | `FeedModuleService` (4 rôles), `IdentityModuleService` (5 rôles) | Un adaptateur implémente plusieurs contrats de rôle. Les clients ne voient que leur rôle (ISP respecté). | Découper si un rôle grossit au-delà de ~60 lignes. |

## 4. DDD — écarts

### D1 — Moderation : domaine anémique (le plus important)

| Constat | Où | Correction |
|---|---|---|
| L'interdiction de signaler son propre contenu est vérifiée dans le handler. | `Reports.cs` l. 31 | `Report.Create(…, ownerId, …)` refuse quand `ownerId == reporterId`. |
| « Ce signalement est déjà traité » vérifié deux fois (handler et `Report.Close`). | `AdminReports.cs` l. 44 | Retirer la vérification du handler ; seul `Close` décide. |
| Décision reçue en texte (`"dismiss"`, `"hide"`…) et analysée par un `switch`. | `AdminReports.cs` l. 51 | Enum `ReportDecision` dans le domaine, lié par le JSON ; décision inconnue refusée à la désérialisation. |

### D2 — Invariants d'un seul agrégat encore dans les handlers

| Module | Règle | Où | Vers |
|---|---|---|---|
| Identity | On ne se bloque pas soi-même. | `Blocks.cs` l. 22 | `UserBlock.Create` |
| Administration | Un admin ne change pas son propre rôle et ne se désactive pas. | `AdminAccounts.cs` l. 64 | `AdminUser.Update(actorId, …)` |
| Services | Profil suspendu : pas de modification d'offre. | `ProviderSelf.cs` l. 98 | `ProviderProfile.EnsureActive()` |
| Services | Un justificatif validé ne se supprime pas. | `ProviderSelf.cs` l. 220 | `ProviderDocument.EnsureDeletable()` |
| Jobs | Secret refusé pour une source qui n'en a pas ; import impossible sans identifiant ni recherche. | `AdminJobs.cs` l. 136, 157-167 | `JobSourceConfig.SetSecret`, `JobSourceConfig.EnsureImportable()` |
| Voyages | Messages du code de remise (bloqué / essais restants) calculés dans le handler. | `Bookings.cs` l. 137-140 | Résultat typé de `Booking.TryDeliver` |

Règles laissées dans Application à juste titre (elles portent sur plusieurs agrégats ou demandent une requête) : plafonds par jour,
« au moins un SuperAdmin actif », unicité d'un nom ou d'une adresse, 30 offres et 5 justificatifs en attente par prestataire,
nombre de publications épinglées, préférences de l'autre membre en messagerie.

### D3 — 23 publications après `SaveChangesAsync`

Un événement publié après l'enregistrement sort de la transaction : un arrêt entre les deux le perd.

| Module | Nombre | Handlers |
|---|---|---|
| Voyages | 10 | `RequestBooking`, `AcceptBooking`, `DeclineBooking`, `CancelBooking`, `DisputeBooking`, `PublishTrip`, `CancelTrip`, `HideTrip`, `ResolveDispute`, `DeleteMemberVoyages` |
| Feed | 3 | `AddComment` (2), `DeleteMemberFeedData` |
| Messaging | 3 | `SendAttachment`, `DirectMessages`, `OfficialMessages` |
| Services | 3 | `CreateServiceRequest`, `CreateReview`, `DecideDocument` |
| Administration | 2 | `UpdateBanner`, `DeleteBanner` |
| Communities | 1 | `DeleteMemberCommunities` |
| Events | 1 | `DeleteMemberEvents` |

Correction : publier avant `SaveChangesAsync` (l'outbox écrit alors l'événement dans la même transaction), puis une règle automatique
qui compte ces publications et doit tomber à 0. `DeliverBookingHandler` est corrigé (03/12, test `Publish_search_book_deliver…` en échec) :
ses deux notifications partent avec l'enregistrement, et un lot en échec distribue désormais les événements déjà validés
(`IEventBatch.AbandonAsync`, scope neuf) au lieu d'attendre `outbox.dispatch`.

### D4 — Événements de domaine : un seul agrégat

Seul `User` (Identity) implémente `IRaisesDomainEvents`. Les notifications de `Booking`, `ServiceRequest` et `Post` sont publiées à la main
par les handlers (`Notify`, `PublishAsync`). À faire après D3 : chaque changement d'état lève son événement, un handler de domaine publie.

### D5 — Observation : signalements implémentés trois fois

Moderation, Services et Voyages ont chacun leur signalement, avec les mêmes règles (« pas son propre contenu », « déjà signalé »).
C'est cohérent avec des contextes bornés distincts. Pas d'action, sauf si une 4ᵉ copie apparaît : alors un objet valeur commun
dans `Shared/Domain`.

## 5. Module par module

| Module | Clean Arch. | SOLID | DDD | Écarts |
|---|---|---|---|---|
| Administration | ✔ | ✔ | ✔ | — (D2, D3 corrigés) |
| AppVersionManagement | ✔ | ✔ | ✔ | — |
| Communities | ✔ | ✔ | ✔ | — (D3 corrigé) |
| Editorial | ✔ | ✔ | ✔ | — (étape reçue en texte, mineur : enum conseillé) |
| Events | ✔ | ✔ | ✔ | — (D3 corrigé) |
| Feed | ✔ | ✔ | ✔ | — (D3, D4 corrigés) |
| Identity | ✔ | ✔ | ✔ | — (D2 corrigé) ; seul module avec événements de domaine |
| Jobs | ✔ | ✔ | ✔ | — (D2 corrigé) |
| Media | ✔ | ✔ | ✔ | Module technique, sans agrégat |
| Messaging | ✔ | ✔ | ✔ | — (D3 corrigé) |
| Moderation | ✔ | ✔ | ✔ | — (D1 corrigé le 03/12) |
| Notifications | ✔ | ✔ | ✔ | — |
| Services | ✔ | ✔ (W1) | ✔ | — (D2, D3, D4 corrigés) |
| Voyages | ✔ | ✔ (W1) | ✔ | — (D2, D3, D4 corrigés) |

Conformes sur les trois principes : **14 modules sur 14** depuis D4 ; 4 au moment de l'audit.
Conformes Clean Architecture et SOLID : **14 sur 14**.

Écarts avec le rapport du 03/12 : Jobs passe de ✔ à ◐ en DDD (règles de configuration des sources trouvées dans les handlers) ;
les `switch` de signalement de Services et Voyages sont désormais notés (W1) ; 23 publications après enregistrement (25 mesurées, 2 corrigées le 03/12) au lieu de ~20.

## 6. Faux positifs écartés

- 11 classes du domaine sans méthode d'instance (`PostLike`, `SavedPost`, `CommunityMember`, `AuditEntry`…) : tables de liaison ou
  journaux sans invariant. Seul `UserBlock` en a un (D2).
- `DomainException` dans `Media/Application` (13) : validation de fichiers d'un module technique, sans agrégat.
- `switch` sur un filtre de requête (`request.Status`, `request.View`, `r.Sort`, `request.Period`) : traduction de paramètres, pas de règle métier.
- `Messaging/Support.cs` « le compte officiel ne s'écrit pas à lui-même » : l'identifiant officiel vient d'un autre module ; la vérification
  reste dans Application.

## 7. Ordre de correction proposé

| Étape | Contenu | Effort |
|---|---|---|
| 0 | Relancer build et tests ; supprimer `Shared/Infrastructure/InMemoryEventBus.cs` (plus référencé) ; commiter. | — |
| 1 | **D1** Moderation : auto-signalement dans `Report.Create`, vérification en double retirée, `ReportDecision` en enum. **Fait le 03/12.** | 0,5 j |
| 2 | **D2** : 6 invariants vers leurs agrégats (Identity, Administration, Services, Jobs, Voyages). **Fait le 03/12.** | 1 j |
| 3 | **D3** : 23 publications avant `SaveChangesAsync` + règle automatique à 0. Voyages d'abord (10). **Fait le 03/12.** | 1 j |
| 4 | **D4** : `Booking`, `ServiceRequest`, `Post` lèvent leurs événements ; plus de `Notify` / `PublishAsync` dans ces handlers. **Fait le 03/12.** | 2 à 3 j |
| — | Optionnel : `RunEditorialStepCommand.Step` en enum ; jeu de démonstration par module. | 0,5 j |

Après les étapes 1 à 3, 11 modules sur 14 seront conformes sur les trois principes ; Feed, Services et Voyages le seront après l'étape 4.

## 8. Suivi

- **D1 fait (03/12)** : `Report.Create(…, targetOwnerId, …)` refuse l'auto-signalement ; `Report.EnsureOpen()` (appelé avant tout effet dans un
  autre module) et `Report.Resolve(ReportDecision, …)` portent « déjà traité » et le statut (Dismiss → classé sans suite, sinon traité) ;
  résolution limitée à `Report.MaxResolution`. `ReportDecision` (Dismiss, Hide, Delete, Suspend) remplace le texte, de la requête HTTP à
  `ReportActions.ApplyAsync` ; la console garde ses valeurs (« hide »…), lues sans tenir compte de la casse. Tests : `ReportDomainTests` (8 cas).
  Reste dans Application, à juste titre : « déjà signalé » (requête sur les autres signalements) et la clôture des signalements frères.
- **D2 fait (03/12)** : `UserBlock.Create` refuse de se bloquer soi-même ; `AdminUser.Update(actorId, …)` refuse de changer son propre rôle ou
  de se désactiver, et `AdminUser.LosesActiveSuperAdmin` dit quand le handler doit compter les SuperAdmin restants ;
  `ProviderProfile.EnsureNotSuspended()` (aussi appelé par `Update`) et `ProviderDocument.EnsureDeletable()` ; `JobSourceConfig.SetSecret` refuse
  une source sans secret et `JobSourceConfig.EnsureImportable()` porte les conditions d'un import manuel ; `Booking.AttemptDelivery` renvoie un
  `DeliveryAttempt` (livré, bloqué par cet essai, essais restants, message). Tous ces messages ne sont plus que dans le domaine.
  Tests sans base : `MemberAndAdminRulesTests` (3), un test de plus dans `ServicesUnitTests` et `JobsUnitTests`, `VoyagesUnitTests` adapté.
  Restent dans Application, à juste titre : « au moins un SuperAdmin actif » (compte des autres comptes), « secret à enregistrer d'abord »
  (le secret peut venir de l'environnement).
- **D3 fait (03/12)** : en suivant aussi les appels indirects (classes d'aide, rappels passés en paramètre), 38 publications corrigées
  au lieu des 23 mesurées : Services 14 (dont 4 rappels de `ServiceRequestChanges`, 3 de `DecideProviderAsync` et 4 dans la
  suppression d'un prestataire), Voyages 10, Feed 5, Messaging 5, Administration 2, Communities 1, Events 1. `ConversationBroadcaster` est séparé en `NotifyRecipientsAsync`
  (avant l'enregistrement) et `BroadcastAsync` (temps réel, après) ; `MessageEditor.ChangeAsync` publie l'événement d'une suppression
  avec elle ; la suppression d'un prestataire (écritures directes) passe par `IModuleDb.InTransactionAsync`.
  Deux compensations étaient perdues (lot abandonné quand la requête échoue) : pièce jointe d'un message refusé (Messaging),
  justificatif audio refusé (Services) ; elles passent par `IEventBus.PublishNowAsync`.
  Garde-fous : règle `Events_are_published_before_the_last_save` (sources) et `Outbox:StrictOrdering` (exception en développement et en
  tests, avertissement en production) ; 3 tests de plus dans `OutboxTests`. Les envois d'e-mails d'Identity restent après
  l'enregistrement : envoi direct, pas un événement. Limite connue : la suppression d'un compte dans Services et Voyages fait encore des
  écritures directes hors transaction (déjà avant cette étape).
- **D4 fait (03/12)** : 29 faits de domaine, un handler de la couche Application par fait.
  - Voyages (14) : `Booking` (demandée, conversation ouverte à l'acceptation, refusée, annulée par un membre, avec le trajet ou par
    suppression du compte de l'expéditeur, expirée, livrée, code bloqué, litige ouvert, litige tranché), `Trip` (masqué par la modération,
    veille du départ), `TripReview` (avis publié) → `VoyagesNotifications.cs`.
  - Services (10) : `ServiceRequest` (envoyée, acceptée, refusée, terminée, annulée, rappel d'avis), `Review` (publié), `ProviderProfile`
    (validé, refusé, suspendu) → `ServicesNotifications.cs` ; `ServiceRequestChanges` et `DecideProviderAsync` n'ont plus de rappel.
  - Feed (5) : `Post` (membres mentionnés, aimée, commentaire ajouté, fichiers libérés à la modification ou à la suppression via
    `Post.Delete()`), `Comment` (réaction) → `FeedDomainEvents.cs`. Le jeu de démonstration retire les événements de ses contenus générés.
  - Notifications explicites gardées à juste titre (plusieurs agrégats ou aucun) : alertes de trajet, avis de suppression de compte pour
    les litiges en cours, décision sur un justificatif, suppression d'un prestataire, publication officielle (contrat `IFeedPublishing`).
  - Images libérées par le profil et les offres d'un prestataire (`ProviderSelf`) : encore publiées par les handlers, avant
    l'enregistrement (atomiques) ; candidates si ces agrégats évoluent.
  - Tests : `Bookings_and_trips_raise_their_events`, `A_cancellation_says_who_cancelled_and_why`, `Requests_reviews_and_providers_raise_their_events`,
    `Posts_and_comments_raise_their_events`.
