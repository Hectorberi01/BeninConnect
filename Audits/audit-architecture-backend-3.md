# Audit Clean Architecture et SOLID — 3e passage (03/12/2026)

Périmètre : `server/src/BeninConnect.Api`, 14 modules, `Shared`, `BackgroundJobs`, `Host`. Le DDD est hors périmètre
(traité ensuite, voir `audit-architecture-backend-2.md`).
Méthode : contrôles automatiques sur les sources (dépendances, signatures, casts, tailles et responsabilités des classes,
taille des interfaces et usage réel par module), puis lecture des points relevés.

**Réserve :** build et tests non relancés depuis les dernières modifications ; verdict valable si `dotnet test` est vert.

## 1. Verdict

| Principe | Verdict |
|---|---|
| Clean Architecture | **Presque conforme** : dépendances entre couches et modules correctes partout ; 3 endpoints font encore du travail de cas d'usage dans la couche Api. |
| SOLID | **Pas encore conforme** : S (6 classes fourre-tout), I (2 contrats trop larges), D/L (2 casts vers `DbContext`, un port qui expose `ChangeTracker`). O : écarts mineurs. |

**Il reste des corrections avant de passer au DDD.** Ordre proposé en section 4 (environ 4 jours).

## 2. Ce qui est vérifié et conforme

- Dépendances : Domain ← Application ← Infrastructure / Api respecté dans les 14 modules ; aucun module ne voit autre chose que les Contracts des autres ; `Shared` ne connaît aucun module ; `BackgroundJobs` ne voit que les Contracts.
- Api ne touche jamais la base ; hubs dans Api ; aucune dépendance Api dans Infrastructure.
- Aucune méthode statique avec accès base ou bus ; aucun handler qui en appelle un autre ; 7 dépendances au plus par classe ; une classe par cas d'usage.
- Liskov : aucune implémentation qui lève `NotImplementedException` / `NotSupportedException`.
- Exceptions acceptées et documentées : EF Core dans Application via les ports `IXxxDb` (ADR 0001) ; `Host` (racine de composition) connaît tous les modules.

## 3. Écarts relevés

### Clean Architecture — logique de cas d'usage dans la couche Api

| # | Où | Écart | Correction |
|---|---|---|---|
| CA1 | `Administration/Api` `GET /admin/system` | L'endpoint assemble lui-même l'état système (`IDatabaseStatus`, `IMediaModule`, `ISender`, durée de fonctionnement). | Query `GetSystemInfoQuery` + handler dans Application. |
| CA2 | `Messaging/Api` `GET /api/messages/{id}/attachment` | Choix de l'utilisateur et vérification du lien signé (`IAttachmentLinks.Verify`) dans l'endpoint : c'est de l'autorisation. | Paramètres du lien passés à `GetAttachmentQuery` ; vérification dans le handler. |
| CA3 | `Feed/Api/SharePage` `GET /user/{id}` | La page de profil (donnée d'Identity) est servie par Feed, qui appelle `IIdentityModule` directement depuis Api ; les pages de partage appellent aussi `IMediaModule.PublicUrl` depuis Api. | Page profil déplacée dans `Identity/Api` avec une query ; URL publique des images fournie par les handlers. |
| CA4 (mineur) | `Moderation/Domain/Report.cs` | Le domaine dépend du Contracts du module (`ReportTarget`). | Enum dans Domain, conversion dans Application. À faire avec l'étape 1 du DDD. |

### SOLID

| # | Principe | Où | Écart | Correction |
|---|---|---|---|---|
| S1 | SRP | `ServicesData` (Services) | 8 méthodes pour 5 rôles : catalogue, réglages, notifications, suppression de prestataire, statistiques de note et de réponse. | `ServicesCatalog`, `ServicesNotifier`, `ProviderRemoval`, `ProviderStats`. |
| S2 | SRP | `VoyagesData` (Voyages) | Activation du module, notifications, notes des voyageurs et aides d'affichage mélangées. | `VoyagesNotifier`, `TravelerScores`, `VoyagesStatus` ; affichage dans une classe statique pure. |
| S3 | SRP | `TripSupport`, `ConversationSupport`, `ServiceRequestSupport` | Chacune charge les agrégats, construit les DTO et envoie des notifications ou du temps réel. | Séparer chargement (`TripLoader`…), présentation (`TripViews`…) et diffusion (`ConversationBroadcaster`…). |
| S4 | SRP | `JobImporter` (Jobs, 289 lignes) | Configuration des sources, import, dédoublonnage, expiration et purge dans une seule classe. | `JobSourceConfigs` (configuration, sources dues), `JobImporter` (import + expiration), `JobDuplicates`. |
| I1 | ISP | `IIdentityModule` | 14 méthodes ; chaque module en utilise 1 à 5 (Editorial : 1, Events : 1, Messaging : 5). | Interfaces de rôle : `IMemberDirectory` (noms, profils), `IMemberRelations` (blocages, messages acceptés), `IOfficialAccount`, `IMemberAdministration` (suspension, stats, export), `IMemberEmails`. |
| I2 | ISP | `IFeedModule` | 13 méthodes pour 3 clients distincts : modération (5), statistiques admin (6), publication éditoriale (1). | `IFeedModeration`, `IFeedStatistics`, `IFeedPublishing`, `IPostVisibility`. |
| D1 | DIP / LSP | `ServicesData.EnsureCatalogAsync`, `EditorialCollector` | Cast du port vers `DbContext` pour manipuler le `ChangeTracker` : Application dépend du type concret, et un autre implémenteur du port casserait. | Méthode `DiscardChanges()` sur le port, implémentée par le DbContext. |
| D2 | DIP | `IJobsDb.ChangeTracker` | Le port expose un type de mécanique EF. | Même méthode `DiscardChanges()` à la place. |
| O1 (mineur) | OCP | `AdminExports` (`"members"`, `"communities"`…), `DemoDataSeeder` | Ajouter un export ou un module oblige à modifier un `switch` ou le seeder central. | Une implémentation `IAdminExport` par export ; un fournisseur de démo par module. Optionnel. |

Les `switch` sur les filtres de liste (`"active"`, `"hidden"`…) traduisent des paramètres de requête : ce ne sont pas des écarts.

### Suivi

- **Étape 1 faite (03/12)** : `IModuleDb` (`SaveChangesAsync`, `DiscardChanges`, `ClearTracking`) hérité par les 13 ports et implémenté par `ModuleDbContext` ; plus de cast vers `DbContext` (Services, Editorial), plus de `ChangeTracker` dans `IJobsDb`, plus d'`EntityState` dans AppVersionManagement. Règle `Application_does_not_use_ef_change_tracking`.
- **Étape 2 faite (03/12)** : `GetSystemInfoQuery` (+ `RuntimeInfo`, `TableCounts`) ; vérification du lien signé dans `GetAttachmentHandler` ; page profil dans `Identity/Api` (`GetSharedProfileQuery`) ; URL d'images calculées par les handlers (`IMediaModule.ImageUrl` remplace `PublicUrl`) ; `ShareSettings` dans `Shared/Application`. Règle `Api_does_not_call_module_contracts`.
- **Étape 3 faite (03/12)** : `IIdentityModule` → `IMemberDirectory`, `IMemberRelations`, `IOfficialAccount`, `IMemberAdministration`, `IMemberEmails` ; `IFeedModule` → `IFeedModeration`, `IFeedStatistics`, `IPostVisibility`, `IFeedPublishing` ; `ICommunitiesModule` (9 opérations, relevé au passage) → `ICommunityDirectory`, `ICommunityAdministration`. 55 classes ne reçoivent plus que les rôles utilisés. `ConversationSummaries` extrait de `ConversationSupport` (sinon 8 dépendances). Règle `Module_contracts_have_at_most_six_operations`.
- **Étape 4 faite (03/12)** : `ServicesData` → `ServicesConfiguration`, `ServicesNotifier`, `ProviderRemoval`, `ProviderStats`, `SearchText` ; `VoyagesData` → `VoyagesAvailability`, `VoyagesNotifier`, `TravelerScores`, `VoyagesFormat` (statique) ; `TripSupport` → `TripStore`, `TripViews`, `TripAlerts` ; `ConversationSupport` → `ConversationStore`, `ConversationBroadcaster`, `MessageEditor`, `BlockCheck` ; `ServiceRequestSupport` → `ServiceRequestStore`, `ServiceRequestChanges`, `ServiceRequestViews`, `OwnContentCheck` ; `JobImporter` → `JobImporter` (import), `JobSourceConfigs`, `JobOfferPages`, `JobDuplicates`, `JobExpiry`.
- **Relevé pendant l'étape 4 (S5, même défaut, non listé au départ)** : `BookingSupport` (chargement + enregistrement + affichage + règle), `AdminVoyageSupport`, `AdminJobSupport`, `AdminReportSupport` (actions + affichage), `AdminEditorialSupport` (étapes de la chaîne + modification + affichage), `PostCommandSupport` (mentions + chargement).
- **S5 fait (03/12)** : `BookingSupport` → `BookingStore`, `OwnContentCheck`, méthodes d'affichage dans `BookingViews` ; `AdminVoyageSupport` → `VoyageReportsCloser`, `AdminVoyageViews` ; `AdminJobSupport` → `JobOfferDecisions`, `AdminJobOfferViews`, `AdminJobSourceViews` (chargement de config dans `JobSourceConfigs`) ; `AdminReportSupport` → `ReportActions`, `AdminReportViews` ; `AdminEditorialSupport` → `EditorialSteps`, `CandidateChanges`, `CandidateViews`, `EditorialMapping` ; `PostCommandSupport` → `PostMentions`, `OwnPosts`. ; relevé au passage : `ProviderSelfSupport` → `MyProviderStore`, `MyProviderViews`.
- **CA4 fait (03/12)** : enum `ReportTargetType` dans `Moderation/Domain` ; `ReportTarget` reste dans les Contracts (Feed, Identity, JSON), converti dans `ModerationModuleService`. `Layers_depend_inwards_only` interdit désormais Domain → Contracts du module.

## 4. Module par module

| Module | Clean Arch. | SOLID | Écarts |
|---|---|---|---|
| Administration | ✔ | ◐ | O1 (exports, optionnel) |
| AppVersionManagement | ✔ | ✔ | — |
| Communities | ✔ | ✔ | — |
| Editorial | ✔ | ✔ | — |
| Events | ✔ | ✔ | — |
| Feed | ✔ | ✔ | — |
| Identity | ✔ | ✔ | — |
| Jobs | ✔ | ✔ | — |
| Media | ✔ | ✔ | — |
| Messaging | ✔ | ✔ | — |
| Moderation | ✔ | ✔ | — (CA4 corrigé) |
| Notifications | ✔ | ✔ | — |
| Services | ✔ | ✔ | — |
| Voyages | ✔ | ✔ | — |

## 5. Ordre de correction proposé

| Étape | Contenu | Effort | Pourquoi dans cet ordre |
|---|---|---|---|
| 1 | **D1, D2** : `DiscardChanges()` sur les ports, plus de cast ni de `ChangeTracker` dans Application. Règle automatique : aucun `DbContext` ni type EF de suivi dans les signatures d'Application. | 0,5 j | Petit, et retire la seule dépendance au concret. |
| 2 | **CA1, CA2, CA3** : la couche Api ne fait plus que traduire HTTP ↔ requête. | 1 j | Termine la Clean Architecture. |
| 3 | **I1, I2** : interfaces de rôle pour Identity et Feed. Règle automatique : 6 méthodes au plus par interface de Contracts. | 1 j | Change des signatures dans tous les modules : à faire avant de toucher aux classes internes. |
| 4 | **S1 à S4** : découpage des classes fourre-tout (chargement / présentation / diffusion). | 1,5 j | Plus long ; profite des contrats déjà découpés. |
| 5 | **O1** (optionnel) : exports en stratégies, démo par module. | 0,5 j | Confort d'évolution. |
| — | **CA4** : fait le 03/12 (voir Suivi). | — | — |

Après les étapes 1 à 4, les 14 modules respecteront la Clean Architecture et SOLID, et le DDD pourra commencer.
