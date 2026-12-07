# Audit d'architecture — Backend BéninConnect (Clean Architecture · SOLID · DDD)

Date : 03/12/2026 · Branche `Amelioration_app` (commit `1fa205e`)
Périmètre : `server/src/BeninConnect.Api` (14 modules, `Shared`, `BackgroundJobs`, `Host`) et `server/tests`.
Méthode : relecture du code source et mesures automatiques (dépendances `using`, taille des handlers, emplacement des règles métier, encapsulation). Le code n'a pas été compilé et les tests n'ont pas été lancés pendant l'audit.

---

## 1. Synthèse

**Verdict global : bonne base, au-dessus de la moyenne pour un monolithe modulaire.** Les frontières entre modules sont saines et protégées par des tests. Le modèle de domaine est riche dans les modules récents (Voyages, Services, Jobs). Les écarts portent surtout sur trois points :

1. **la fiabilité des événements entre modules** : aucune garantie de livraison, ce qui est risqué pour la suppression de compte (RGPD) ;
2. **de la logique de cas d'usage placée dans Infrastructure** (les `*ModuleService`), dupliquée et parfois divergente ;
3. **la granularité des handlers** : des classes qui regroupent jusqu'à 22 handlers, contraire au principe de responsabilité unique (SRP).

| Axe | Note | Résumé |
|---|---|---|
| Frontières entre modules | **A** | Aucune référence à l'intérieur d'un autre module ; tout passe par `Contracts`. Un DbContext et un schéma par module, sans clé étrangère entre modules. Vérifié par `ArchitectureTests`. |
| Clean Architecture (sens des dépendances) | **B** | Domain ne dépend d'aucun framework. Application dépend d'EF Core (55 fichiers, compromis assumé). 5 endpoints et 3 services d'Infrastructure contournent la couche Application. |
| SOLID | **B−** | Les ports et adaptateurs sont bien faits (DIP/OCP : `IJobOfferSource`, `ILlmClient`, `IMediaStorage`…). SRP/ISP en défaut : handlers regroupés en grosses classes, beaucoup de dépendances injectées, helpers statiques. |
| DDD tactique | **B** | Entités encapsulées (0 setter public), fabriques, invariants dans le domaine (137 règles côté Domain contre 86 côté Application). Manquent : value objects, événements de domaine, gestion de la concurrence hors Voyages. Certaines collections mutables sont exposées. |
| DDD stratégique | **B+** | Découpage en bounded contexts cohérent (Admin séparé des membres, Voyages isolé et activable). Media est un module technique présenté comme un module métier. |
| Tests d'architecture et de domaine | **B** | 6 tests d'architecture et 161 tests au total. Les tests d'architecture s'appuient sur des regex et laissent des angles morts. Le domaine d'Identity n'a aucun test unitaire. |

### Ce qui est bien fait (à conserver)

- **Structure de chaque module** : `Contracts / Domain / Application / Infrastructure / Api` partout. `Shared` ne connaît aucun module et `BackgroundJobs` ne voit que les `Contracts`.
- **Médiateur maison** (`Shared/Application/Mediator.cs`) : CQRS explicite (`ICommand` / `IQuery`), validation avant le handler, sans dépendance externe.
- **Domaine encapsulé** : constructeurs privés, fabriques `Create(...)` et méthodes métier (`Post.Edit`, `Trip.RequestBooking`, `Report.Close`). Aucun `{ get; set; }` public dans les 14 domaines.
- **Dépendances externes derrière des ports** définis dans Application (`IEmailSender`, `IPushSender`, `ILlmClient`, `IJobOfferSource`, `IOffsiteBackupStore`…). Ajouter une source d'emploi revient à ajouter une classe, sans modifier le reste (OCP).
- **Temps injecté** (`TimeProvider`) : aucun `DateTime.UtcNow` dans Domain ou Application.
- **Voyages, module de référence** : l'agrégat `Trip` contient les `Booking` et garde l'invariant de capacité, avec un verrou optimiste `xmin` et la gestion de `DbUpdateConcurrencyException`.
- **Chiffrement des messages** porté par la persistance (convertisseur) : le domaine Messaging l'ignore.

---

## 2. Constats transverses (par gravité)

### T1 — ÉLEVÉE · Événements d'intégration sans garantie de livraison

**Où :** `Shared/Infrastructure/InMemoryEventBus.cs`, `Identity/Application/DeleteAccount.cs:34-48`.

`AccountRemoval` supprime l'utilisateur, appelle `SaveChangesAsync`, **puis** publie `MemberDeleted` en mémoire. Le bus **avale les exceptions** des abonnés (`catch … LogError`). Si un abonné échoue (Feed, Messaging, Communities…) ou si le processus redémarre entre les deux étapes :

- le compte disparaît d'Identity mais **ses publications, messages, adhésions et notifications restent** dans les autres modules. C'est un risque RGPD, alors que la fonction « Supprimer mon compte » est publiée sur les stores ;
- aucun mécanisme de reprise ne s'en charge : `AccountsCleanupJob` ne traite que les comptes non vérifiés.

Même problème pour `ImagesReleased` et `AttachmentsReleased` (fichiers orphelins sur R2), mais `OrphanMediaJob` limite les dégâts.

**Correction :** une **Outbox par module**. L'événement est écrit dans la table `<schema>.outbox_messages` **dans le même `SaveChanges`** que l'agrégat. Un `BackgroundJob` le distribue ensuite avec des tentatives répétées, et les handlers sont idempotents (table `inbox` ou opérations naturellement idempotentes comme « supprimer tout ce qui appartient à X »). C'est aussi la condition pour découper le monolithe plus tard : le bus en mémoire pourra être remplacé par un broker sans toucher aux modules.

### T2 — ÉLEVÉE · Logique de cas d'usage dans Infrastructure (`*ModuleService`)

**Où :** `Feed/Infrastructure/FeedModuleService.cs` (4 `SaveChanges`, 1 publication d'événement), `Identity/Infrastructure/IdentityModuleService.cs` (2 `SaveChanges` et une règle métier ligne 91), `Communities/Infrastructure/CommunitiesModuleService.cs`.

Les implémentations des contrats publics (`IFeedModule`, `IIdentityModule`…) contiennent des cas d'usage complets : validation, vérification auprès d'un autre module, création, publication d'événement. Elles **dupliquent** les handlers d'Application, et ces copies **divergent déjà** :

> `IFeedModule.DeletePostAsync` (appelé par la modération, `Moderation/Application/AdminReports.cs:97`) supprime la publication **sans publier `ImagesReleased`**, alors que `DeleteMyPostHandler` le fait. Les médias d'une publication supprimée par la modération ne sont donc libérés que par le balayage des orphelins.

**Correction :** déplacer ces implémentations dans `Application` (par exemple `Feed/Application/FeedModuleFacade.cs`). Elles y délèguent aux commandes et requêtes existantes (`ISender`) ou à un service applicatif partagé. Infrastructure ne garde que les adaptateurs techniques.

### T3 — MOYENNE · Application couplée à EF Core (`IXxxDb` expose des `DbSet<T>`)

**Où :** 55 fichiers d'Application, par exemple `Feed/Application/Posts.cs:11` et `Voyages/Application/VoyagesAbstractions.cs:9`.

C'est le compromis du template « Clean Architecture » de Jason Taylor. Il se défend pour les **lectures** (projections LINQ efficaces), mais il a trois effets :

- les handlers ne se testent pas sans base de données (les tests d'Application sont tous des tests d'intégration via `ApiFactory`) ;
- exposer un `DbSet` d'**entité enfant** permet de contourner la racine d'agrégat. Par exemple `DbSet<Booking>` dans `IVoyagesDb` permet de modifier une réservation sans passer par `Trip` (`Bookings.cs:207` charge un `Booking` suivi par EF hors de son agrégat) ;
- c'est le principal frein à un découpage futur, car la persistance n'est pas isolée.

**Correction (proportionnée) :** ne pas tout réécrire en repositories. Formaliser la règle dans un ADR : **lectures via `IQueryable` en lecture seule, écritures via la racine d'agrégat**. Concrètement :

1. retirer des interfaces `IXxxDb` les `DbSet` d'entités enfants (`Bookings`, `Comments` si `Comment` dépend de `Post`, etc.) ou les exposer en `IQueryable<T>` sans suivi ;
2. ajouter un test d'architecture qui interdit `db.<EntitéEnfant>.Add/Remove` dans Application ;
3. plus tard, et seulement sur les agrégats sensibles (Trip, ProviderProfile, Conversation), introduire un repository.

### T4 — MOYENNE · Handlers regroupés en grosses classes (SRP / ISP)

Une seule classe implémente de nombreux `IRequestHandler<,>` et reçoit l'union de leurs dépendances :

| Classe | Handlers | Dépendances | Fichier |
|---|---|---|---|
| `AdminServiceHandlers` | 22 | 6 | `Services/Application/AdminServices.cs` (617 lignes) |
| `ConversationHandlers` | 15 | **11** (dont `ISender`) | `Messaging/Application/Conversations.cs` |
| `AdminEditorialHandlers` | 13 | 8 | `Editorial/Application/AdminEditorial.cs` |
| `AdminJobHandlers` | 12 | 6 | `Jobs/Application/AdminJobs.cs` |
| `AdminVoyageHandlers` | 12 | 5 | `Voyages/Application/AdminVoyages.cs` |
| `CommunityHandlers` | 12 | 5 | `Communities/Application/Communities.cs` |
| `BookingHandlers` | 11 | 7 | `Voyages/Application/Bookings.cs` |
| `ServiceRequestHandlers` | 11 | 6 | `Services/Application/ServiceRequests.cs` |
| `PostCommandHandlers` | 10 | 7 | `Feed/Application/Posts.cs` |

Conséquences : chaque requête construit toutes les dépendances, les fichiers sont longs à relire, les conflits Git sont fréquents et les responsabilités se mélangent. `ConversationHandlers` injecte en plus **`ISender`** : un handler qui renvoie vers le médiateur cache des dépendances et peut créer des cycles.

**Correction :** une classe par cas d'usage, rangée en *vertical slice* (`Feed/Application/Posts/CreatePost.cs` avec la commande, le validateur et le handler). La logique commune (`PostAccess`) reste un service injecté. Le refactoring est mécanique et peut se faire module par module.

### T5 — MOYENNE · Fuites d'encapsulation : collections mutables exposées

14 propriétés `public List<T> X { get; private set; }` : le `private set` n'empêche pas `entity.X.Add(...)`.

Le cas le plus sensible est **`Trip.Bookings`** (`Voyages/Domain/Trip.cs:47`) : un `trip.Bookings.Add(...)` contourne `RequestBooking` et donc l'invariant de capacité. Autres cas : `Post.Images/Tags/MentionIds`, `User.Interests`, `ServiceOffering.Images`, `Trip.AcceptedCategories`, `PushDevice.MutedCategories`, `HomeBanner.Actions`, `JobSourceConfig.Searches`…

Aucun appel externe de ce type n'existe aujourd'hui (vérifié) : c'est une protection à poser, pas un bug actif.

**Correction :**
```csharp
private readonly List<Booking> _bookings = [];
public IReadOnlyList<Booking> Bookings => _bookings;
// EF : b.Navigation(t => t.Bookings).UsePropertyAccessMode(PropertyAccessMode.Field);
```
Pour les listes de primitives (collections primitives EF), utiliser un champ privé et `IReadOnlyList<string>`.

### T6 — MOYENNE · Concurrence : un seul module protégé

Seul Voyages a un jeton de concurrence (`xmin`). Ailleurs, des mises à jour concurrentes peuvent se perdre (lecture, modification puis sauvegarde par deux requêtes en même temps) :

- compteurs : `Post.Share()` → `ShareCount++`, `CommentCount++`, `ReportCount++` (Jobs, Services, Voyages) ;
- recalculs : `ServicesAbstractions.RefreshRatingAsync` et `RefreshResponseStatsAsync` ;
- transitions d'état : acceptation d'une demande de service, clôture de signalement, adhésion à une communauté pleine, inscription à un événement complet.

**Correction :** une convention dans `ModuleDbContext` qui ajoute `xmin` à toutes les racines d'agrégat, avec une gestion centralisée de `DbUpdateConcurrencyException` (HTTP 409, `ProblemExceptionHandler`). Pour les compteurs très sollicités, utiliser `ExecuteUpdateAsync(s => s.SetProperty(p => p.ShareCount, p => p.ShareCount + 1))`.

### T7 — MOYENNE · La couche Api contourne la couche Application

Endpoints qui injectent directement un DbContext ou un `IXxxDb` :

| Endpoint | Fichier |
|---|---|
| `GET /post/{id}` (page de partage) | `Feed/Api/SharePage.cs:24` |
| `GET /events/{id}` | `Events/Api/EventSharePage.cs:20` |
| `GET /community/{id}` | `Communities/Api/CommunitySharePage.cs:17` |
| `GET /api/admin/system` | `Administration/Api/AdministrationModule.cs:195` (`AdministrationDbContext`) |
| `GET /api/trips/status` | `Voyages/Api/VoyagesModule.cs:69` |
| `OnTokenValidated` (JWT) | `Identity/Api/IdentityModule.cs:86` : requête sur `IdentityDbContext` **à chaque requête authentifiée** |

Effet concret : **des règles sont dupliquées**. La règle « publication visible publiquement » (`!IsHidden && Visibility == Public`) est réécrite dans `SharePage` alors qu'elle existe dans `PostAccess`.

**Correction :** créer les requêtes `GetSharedPostQuery`, `GetSharedEventQuery`, `GetSharedCommunityQuery`, `GetSystemInfoQuery` et `GetVoyagesStatusQuery`. Porter la règle de visibilité dans le domaine (`post.IsPubliclyVisible`) ou dans une spécification réutilisable. Pour la suspension, passer par `IIdentityModule.IsSuspendedAsync` avec un cache court (IMemoryCache, 1 à 5 min) ou par un claim invalidé lors de la suspension.

### T8 — FAIBLE · Exceptions mal placées ou mal utilisées

- `NotFoundException` et `ForbiddenException` sont dans `Shared/Domain`. Ce sont des notions d'application (ressource, autorisation), pas des invariants métier. À déplacer dans `Shared/Application`. Les `ForbiddenException` du domaine qui expriment une règle métier (« seul l'auteur… ») peuvent rester sous forme de `DomainException` dédiée.
- `DomainException` sert à des **erreurs techniques** : `pg_dump n'est pas installé`, `délai dépassé`, `archive gzip corrompue` (`Administration/Infrastructure/BackupStore.cs`, `AdministrationTasks.cs`). Elles renvoient un **HTTP 400** au client alors que la panne vient du serveur. **Correction :** une `InfrastructureException` traduite en 503 ou 500.

### T9 — FAIBLE · Obsession des types primitifs (pas de value objects)

`Email` est une `string`, normalisée par une méthode statique de `User`. `PricePerKg` est un `decimal` et la devise est passée à part (`Trip.cs:283`). Les poids sont des `decimal`. Tous les identifiants sont des `Guid` interchangeables : par exemple `Report.TargetId` peut désigner un post, un commentaire, un membre ou une communauté.

**Correction progressive :** `Email`, `Money(Amount, Currency)`, `Weight` (kg) et `PhoneNumber` en `readonly record struct` avec une conversion EF. Les identifiants fortement typés (`UserId`, `PostId`) sont optionnels : le gain est réel mais le coût élevé sur une base déjà en production.

### T10 — FAIBLE · Pas d'événements de domaine

Les effets de bord (notifications, libération de médias) sont orchestrés à la main dans chaque handler (`bus.PublishAsync` après `SaveChanges`), d'où les oublis du type T2. Une fois l'Outbox (T1) en place, les agrégats peuvent lever des événements de domaine (`PostDeleted`, `BookingAccepted`…). Ils sont collectés dans `SaveChanges` puis traduits en événements d'intégration dans l'Outbox. Le handler ne peut plus « oublier » l'événement.

### T11 — FAIBLE · Helpers statiques qui prennent la base en paramètre (DIP)

`ServicesAbstractions.RefreshRatingAsync / RefreshResponseStatsAsync / DeleteProviderAsync / EnsureCatalogAsync`, `VoyagesData.IsEnabledAsync / ScoresAsync`, `AccountRemoval.RemoveAsync` et `AppVersions...ReleasesAsync`. Ces méthodes contiennent de la logique métier (calcul de note, suppression en cascade), mais leurs dépendances sont cachées et elles ne peuvent pas être remplacées en test. **Correction :** des services injectables (`ProviderStatsService`, `VoyagesSettingsReader`, `AccountRemovalService`), ou des services de domaine quand le calcul est purement métier.

### T12 — FAIBLE · Emplacements à revoir

- `Messaging/Infrastructure/Realtime/ChatHub.cs` : un Hub SignalR est un **point d'entrée** (présentation) et a sa place dans `Messaging/Api`. Il lit aussi `IMessagingDb` directement.
- `Media/Domain` ne contient qu'une énumération et du parsing binaire (`ImageMetadata`, `VideoFile`). C'est de la technique : Media est un **module générique**, il n'a pas besoin de DDD. Déplacer ce parsing dans `Media/Infrastructure` et documenter ce statut.
- `Feed/Domain/Post.cs:34` et `Moderation/Domain/Report.cs` dépendent de leurs `Contracts` (`FeedLimits`, `ReportTarget`) : le domaine est alors contraint par le contrat public. C'est acceptable, mais il serait plus propre de garder la source de vérité dans le domaine et de dupliquer la constante dans le contrat (un test garantit l'égalité).
- `Program.cs` référence `Identity.Application` et `Identity.Infrastructure` (`AuthSettings`, `EmailSettings`). La validation de production pourrait passer par `IModule` (`ValidateConfiguration`).
- `NotificationsDbContext` implémente `IModuleStatistics` : le DbContext a alors deux responsabilités (SRP).

### T13 — FAIBLE · Angles morts des tests

- `ArchitectureTests` s'appuie sur des regex dans le texte source. Il ne voit ni les noms qualifiés sans `using`, ni l'injection de types par réflexion. Il ne vérifie pas non plus : Api → `Infrastructure.Persistence`, Infrastructure → `Microsoft.AspNetCore.SignalR`, les cas d'usage dans Infrastructure, ni les `DbSet` d'entités enfants.
- Tests unitaires de domaine : Services, Voyages et Jobs sont bien couverts, plus 8 tests génériques. **Rien sur `User`** (vérification d'email, réinitialisation du mot de passe, suspension), alors que l'audit de sécurité du 13/11 y a relevé une faille critique. Peu de choses sur `Conversation`, `Community` et `UpdateCampaign`.

---

## 3. Fiche par module

Légende : **OK** conforme · **~** partiel · **KO** écart notable.

| Module | Clean Arch. | SOLID | DDD | Points principaux |
|---|---|---|---|---|
| **Voyages** | ~ | ~ | **OK** | Module de référence : agrégat `Trip` avec ses `Booking`, `xmin`, 33 règles dans le domaine. À corriger : `Trip.Bookings` mutable (T5), `DbSet<Booking>` exposé (T3), `/api/trips/status` lit la base directement (T7), helpers statiques `VoyagesData` (T11), `BookingHandlers` 11×7 (T4). |
| **Services** | OK | **KO** | ~ | Domaine riche (43 règles, `ProviderProfile`, `ServiceOffering`). `AdminServiceHandlers` = 22 handlers sur 617 lignes (T4). Logique de note et de suppression dans des statiques (T11). Pas de concurrence sur les demandes ni la note (T6). |
| **Jobs** | OK | **OK** | OK | Port `IJobOfferSource` et 4 adaptateurs (Adzuna, France Travail, Remotive, ReliefWeb) : bon exemple d'OCP. `AdminJobHandlers` 12×6 (T4). `ReportCount++` (T6). |
| **Feed** | **KO** | ~ | ~ | `Post` riche. `FeedModuleService` duplique des cas d'usage, et `DeletePostAsync` oublie `ImagesReleased` (T2). `SharePage` lit la base et réécrit la règle de visibilité (T7). Listes mutables (T5). Compteurs sans protection (T6). Domain → Contracts (T12). |
| **Identity** | ~ | ~ | ~ | Agrégat `User` correct. **Suppression de compte non fiable** (T1). `OnTokenValidated` interroge le DbContext à chaque requête (T7). Règle métier dans `IdentityModuleService:91` (T2). `Email` en `string` (T9). Aucun test unitaire du domaine (T13). |
| **Messaging** | ~ | **KO** | OK | Chiffrement bien isolé. `ConversationHandlers` = 15 handlers, 11 dépendances et `ISender` (T4). `ChatHub` dans Infrastructure, avec accès direct à la base (T12). `PresenceTracker` en mémoire, à revoir le jour où plusieurs instances tourneront. |
| **Communities** | ~ | ~ | OK | Invariants testés (le propriétaire ne peut pas partir, adhésion en attente pour une communauté privée). Suppression et publication d'événement dans `CommunitiesModuleService` (T2). Page de partage qui lit la base (T7). `CommunityHandlers` 12×5. |
| **Events** | ~ | OK | ~ | Domaine mince mais juste (événement complet, date dans le futur). Page de partage qui lit la base (T7). Inscription concurrente à un événement complet non protégée (T6). |
| **Moderation** | OK | OK | OK | Module propre (`Report.Close` garde l'état). Dépend de `IFeedModule.DeletePostAsync`, qui hérite du défaut T2. Domain → Contracts (`ReportTarget`, T12). |
| **Notifications** | OK | ~ | ~ | Domaine générique (0 règle) : acceptable pour un sous-domaine de support. Le DbContext implémente `IModuleStatistics` (T12). |
| **Editorial** | OK | ~ | OK | Ports `ILlmClient` et `IFeedReader` bien faits. `AdminEditorialHandlers` 13×8 (T4). |
| **AppVersionManagement** | OK | ~ | **OK** | Règles dans le domaine (8 côté Domain, 0 côté Application). `AdminAppVersionHandlers` 8×6. Helper statique `ReleasesAsync` (T11). |
| **Administration** | **KO** | ~ | ~ | `/system` injecte `AdministrationDbContext` (T7). `DomainException` utilisée pour des pannes techniques de sauvegarde (T8). `AdminExportHandlers` à 9 dépendances, normal pour un module d'agrégation qui doit rester en lecture. `HomeBanner.Actions` mutable (T5). |
| **Media** | OK | OK | n/a | Module technique : le dossier `Domain` contient du parsing binaire (T12). Il faut l'assumer comme module générique, sans DDD. |

---

## 4. Plan de correction

Ordre : d'abord le risque (données, RGPD), ensuite les garde-fous automatiques, puis le refactoring de fond par petites étapes. Les estimations sont pour une personne seule.

### Phase 0 — Correctifs immédiats (≈ 1 jour)

| # | Action | Constat | Critère de fin |
|---|---|---|---|
| 0.1 | `FeedModuleService.DeletePostAsync` et `DeleteCommentAsync` publient `ImagesReleased`, en réutilisant la logique de `PostDeletion` | T2 | Test : une suppression par la modération libère les médias |
| 0.2 | Job de **réconciliation des comptes supprimés** : chaque module purge les données dont l'`AuthorId`/`UserId` n'existe plus (`IIdentityModule.ExistsAsync` par lot), chaque nuit | T1 (filet de sécurité en attendant l'Outbox) | Test : abonné en échec puis job → plus aucune donnée orpheline |
| 0.3 | `InfrastructureException` traduite en 503 ; remplacer les `DomainException` techniques de `BackupStore` et `AdministrationTasks` | T8 | Une panne de `pg_dump` renvoie 503 |
| 0.4 | Encapsuler `Trip.Bookings` (champ privé, `IReadOnlyList`, accès EF par champ) | T5 | Test de domaine vert, migration vide |

### Phase 1 — Garde-fous automatiques (≈ 1 à 2 jours)

Les ajouter **avant** le refactoring, pour qu'il ne recrée pas les écarts.

1. Passer de `ArchitectureTests` (regex) à **NetArchTest.Rules** ou **ArchUnitNET**, qui travaillent sur l'assembly compilé et donc sur les namespaces réels du projet unique, puis ajouter ces règles :
   - les types de `*.Api` ne dépendent pas de `*.Infrastructure.Persistence` (sauf la classe `XxxModule`, pour l'enregistrement DI) ;
   - les types de `*.Infrastructure` n'appellent pas `SaveChangesAsync` hors des classes `*DbContext`, `*Job` et `*Task` (liste d'exceptions explicite) ;
   - aucune classe d'Application n'implémente plus de N `IRequestHandler` (N = 1 à terme ; commencer à 22 et baisser au fil du refactoring) ;
   - aucune classe d'Infrastructure ne dérive de `Hub` ;
   - `Domain` n'expose aucune propriété publique de type `List<>` (règle par réflexion).
2. Écrire l'**ADR « Accès aux données »** (lectures en `IQueryable`, écritures par la racine d'agrégat, pas de `DbSet` d'entité enfant dans `IXxxDb`) et l'**ADR « Événements »** (Outbox, idempotence).
3. Tests unitaires du domaine `User` : vérification d'email (codes, tentatives, expiration), réinitialisation du mot de passe, suspension.

### Phase 2 — Fiabilité et cohérence (≈ 4 à 6 jours)

| # | Action | Constat |
|---|---|---|
| 2.1 | **Outbox par module** : table `outbox_messages` dans chaque schéma, écrite par un `SaveChanges` surchargé dans `ModuleDbContext` ; `OutboxDispatchJob` dans `BackgroundJobs/` (visible dans la page « Tâches planifiées ») avec tentatives répétées et backoff ; `IEventBus.PublishAsync` se contente d'enregistrer l'événement | T1 |
| 2.2 | Handlers d'événements idempotents (table `inbox_messages` ou opérations naturellement idempotentes) ; commencer par `MemberDeleted`, `ImagesReleased`, `NotificationRequested` | T1 |
| 2.3 | Convention `xmin` sur toutes les racines d'agrégat dans `ModuleDbContext` et traduction de `DbUpdateConcurrencyException` en 409 dans `ProblemExceptionHandler` ; `ExecuteUpdateAsync` pour `ShareCount`, `CommentCount` et `ReportCount` | T6 |
| 2.4 | Déplacer les implémentations des contrats (`FeedModuleService`, `IdentityModuleService`, `CommunitiesModuleService`) dans `Application/*ModuleFacade.cs`, qui délèguent aux handlers et services ; Infrastructure ne garde que les adaptateurs | T2 |
| 2.5 | Requêtes pour les endpoints qui contournent Application (pages de partage ×3, `/system`, `/trips/status`) ; règle de visibilité dans le domaine (`Post.IsPubliclyVisible`) ; vérification de suspension via `IIdentityModule` avec cache | T7 |

### Phase 3 — Refactoring SOLID, module par module (≈ 6 à 10 jours, étalés)

Un module par PR, dans cet ordre (le plus douloureux d'abord) : **Services → Messaging → Editorial → Jobs → Voyages → Communities → Feed → le reste**.

Pour chaque module :
1. éclater les classes de handlers en une classe par cas d'usage (`Application/<Feature>/<UseCase>.cs`) ;
2. retirer `ISender` des handlers (`ConversationHandlers`) et extraire la logique partagée dans un service injecté ;
3. remplacer les helpers statiques par des services injectables ou des services de domaine (T11) ;
4. encapsuler les collections restantes (T5) ;
5. retirer de `IXxxDb` les `DbSet` d'entités enfants (T3) ;
6. faire baisser le seuil de la règle « N handlers par classe ».

En parallèle : déplacer `ChatHub` dans `Messaging/Api`, déplacer le parsing de `Media/Domain` dans Infrastructure, retirer `IModuleStatistics` du `NotificationsDbContext` (T12), déplacer `NotFoundException` et `ForbiddenException` dans `Shared/Application` (T8).

### Phase 4 — Approfondissement DDD (optionnel, au fil des évolutions)

- Value objects `Email`, `Money`, `Weight` et `PhoneNumber` (T9). Commencer par `Money` avant le **wallet** de paiement des colis : manipuler de l'argent en `decimal` sans devise est la source d'erreurs la plus coûteuse.
- Événements de domaine levés par les agrégats et traduits en événements d'intégration dans l'Outbox (T10).
- Repositories pour les agrégats les plus sensibles (`Trip`, `ProviderProfile`, `Conversation`, puis `Wallet`).
- Identifiants fortement typés, seulement pour les **nouveaux** modules (Wallet, Billetterie).

### Récapitulatif

| Phase | Effort | Gain principal |
|---|---|---|
| 0 | ~1 j | Supprime le bug de médias et pose un filet RGPD |
| 1 | 1 à 2 j | Les écarts ne peuvent plus revenir |
| 2 | 4 à 6 j | Événements fiables, cohérence des données, monolithe prêt à être découpé |
| 3 | 6 à 10 j | Code lisible et testable, conforme SRP/ISP/DIP |
| 4 | continu | Domaine plus expressif, prérequis pour le wallet |

**Recommandation :** faire les phases 0 et 1 tout de suite, puis la phase 2 **avant** d'attaquer le wallet ou la billetterie. Ces deux modules manipuleront de l'argent et auront besoin d'événements fiables, de verrous optimistes et de value objects.

---

## 5. Suivi des corrections (03/12/2026)

| Phase | État | Ce qui est fait |
|---|---|---|
| 0 | Fait | Médias libérés par la modération ; tâche `identity.orphan-member-data` (réconciliation des comptes supprimés, `IMemberReferences`) ; `InfrastructureException` → 503 ; `Trip.Bookings` en lecture seule |
| 1 | Fait | Règles sur le code compilé avec listes d'écarts (`ArchitectureTests.Compiled.cs`) ; ADR 0001 et 0002 ; tests du domaine `User` ; **faille `verify-email` corrigée** |
| 2 | Fait | Endpoints et contrats via Application ; verrou `xmin` sur les racines + 409 + compteurs atomiques ; outbox (`outbox.messages`, tâche `outbox.dispatch`) écrite dans la transaction du module (ADR 0002, étape 2) |
| 3 | Fait | 36 classes de handlers découpées en 258 handlers (une classe par cas d'usage) ; plus d'`ISender` dans les handlers ; `ServicesData`, `VoyagesData`, `AccountRemoval` injectés (T11) ; 13 collections du domaine en `IReadOnlyList` (T5, liste d'écarts vide) ; `IModuleStatistics` sorti du `NotificationsDbContext` (T12, règle `DbContexts_only_implement_their_database_port`) ; lecture des fichiers sortie du domaine : `IMediaFormats` (Media) et `IImageSizeReader` (Administration), règle `Domain_does_not_parse_binary_content` ; `NotFoundException` / `ForbiddenException` dans `Shared/Application`, le domaine lance `ActionNotAllowedException` (403), Domain ne voit plus `Shared.Application` (T8) ; `ChatHub` dans `Messaging/Api` (requête « en train d'écrire » par `ISender`) ; `IVoyagesDb.Bookings` et `IAppVersionsDb.Recipients` en `IQueryable` (T3) |
| 4 | Lancée | Objets valeur `Money`, `Weight`, `EmailAddress`, `PhoneNumber` ; événements de domaine (pilote `EmailVerified` → `MemberVerified`) ; ADR 0003 |

Reste à faire :
- Publications encore placées après `SaveChangesAsync` (non atomiques) : à déplacer au fil des évolutions.
- Phase 4, au fil des évolutions : autres agrégats en événements de domaine (`Trip`/`Booking`, `Post`), `Money` stocké en type complexe avec le wallet, repository et identifiants typés pour les nouveaux modules.
