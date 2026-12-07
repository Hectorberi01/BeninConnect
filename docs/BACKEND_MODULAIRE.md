# Backend : monolithe modulaire

Un seul projet, `server/src/BeninConnect.Api`, déployé en un seul conteneur. Le code est découpé en 14 modules
indépendants, chacun en Clean Architecture, pour pouvoir extraire un module en service séparé sans réécriture.

## Arborescence

```
BeninConnect.Api/
├── Program.cs           composition : noyau commun, puis chaque module
├── Host/                configuration de production, démarrage de la base, jeu de démonstration
├── BackgroundJobs/      planificateur unique de toutes les tâches de fond
├── Shared/              noyau commun, ne connaît aucun module
│   ├── Domain/          objets valeur (Money, Weight, EmailAddress, PhoneNumber), exceptions métier, événements de domaine
│   ├── Application/     médiateur CQRS, validation, IEventBus, IModuleDb, tâches planifiées
│   ├── Infrastructure/  ModuleDbContext, outbox, JWT, hachage des mots de passe
│   └── Api/             erreurs en ProblemDetails, utilisateur courant, IModule
└── Modules/<Module>/
    ├── Contracts/       SEULE partie visible des autres modules : interfaces, DTO, événements d'intégration
    ├── Domain/          agrégats, entités, objets valeur, règles ; aucun framework
    ├── Application/     commandes, requêtes, handlers, ports (IXxxDb…), réactions aux événements
    ├── Infrastructure/  DbContext et migrations, implémentation du contrat, services techniques
    └── Api/             <Module>Module : enregistrement des services et routes HTTP
```

Sens des dépendances, vérifié par les tests :

```mermaid
flowchart LR
    Api --> Application
    Infrastructure --> Application
    Application --> Domain
    Application --> Contracts
    Infrastructure --> Contracts
    Application -.->|Contracts uniquement| Autres[Autres modules]
```

Le domaine ne dépend que du noyau `Shared.Domain`, pas même des `Contracts` de son module.

## Modules

| Module | Schéma | Rôle | Contrats utilisés |
|---|---|---|---|
| Identity | `identity` | Inscription, connexion, profil, confidentialité, blocages, suppression de compte | Administration, Communities, Events, Feed, Media, Messaging, Moderation, Notifications |
| Communities | `communities` | Communautés publiques ou privées, adhésions, demandes | Administration, Feed, Identity, Media |
| Feed | `feed` | Publications, commentaires, réactions, mentions, hashtags, partage | Administration, Communities, Identity, Media, Moderation |
| Events | `events` | Événements de communauté, participations | Administration, Communities, Identity, Media |
| Messaging | `messaging` | Discussions temps réel, pièces jointes, chiffrement, support | Administration, Feed, Identity, Media |
| Notifications | `notifications` | Notifications, appareils push, diffusions du compte officiel | Communities, Feed, Identity, Messaging |
| Moderation | `moderation` | Signalements et décisions | Administration, Communities, Feed, Identity |
| Jobs | `jobs` | Offres d'emploi importées, favoris, modération des offres | Administration, Identity |
| Services | `services` | Prestataires, offres, justificatifs, demandes, avis | Administration, Identity, Media, Messaging, Notifications |
| Voyages | `voyages` | Trajets, réservations, livraison par code, litiges, avis | Administration, Identity, Messaging, Notifications |
| Editorial | `editorial` | Compte officiel : collecte, rédaction assistée, validation, publication | Administration, Communities, Feed, Identity, Media |
| AppVersionManagement | `app_versions` | Versions installées, relances de mise à jour validées par l'équipe | Administration, Identity, Notifications |
| Administration | `administration` | Comptes et rôles admin, audit, tableau de bord, exports, bannières, sauvegardes | Communities, Events, Feed, Identity, Media, Messaging, Moderation |
| Media | — | Photos et vidéos (disque ou S3), pièces jointes privées | aucun |

`Administration/Contracts` porte les permissions de la console : chaque module y déclare ses routes d'administration
(`/api/admin/...`) avec la permission requise.

## Rôle de chaque couche

**Domain.** Les agrégats protègent leurs règles : un `Trip` refuse une réservation au-delà de sa capacité,
un `Report` refuse l'auto-signalement, un `AdminUser` refuse de retirer le dernier SuperAdmin actif.
Les montants et poids passent par des objets valeur. Un changement d'état significatif lève un événement de domaine
(`BookingDelivered`, `ProviderApproved`…). Aucune référence à EF Core ni à ASP.NET.

**Application.** Un handler par commande ou requête. Il charge l'agrégat par son port (`IVoyagesDb`), appelle une méthode
du domaine et enregistre. Les lectures projettent directement vers un DTO, sans suivi EF.
Les classes `*Store` (chargement avec contrôle d'accès) et `*Views` (projections) évitent la duplication entre handlers.

**Infrastructure.** `DbContext` du module, migrations, implémentation du contrat pour les autres modules,
services techniques (chiffrement, client S3, sources d'offres, client LLM).

**Api.** `<Module>Module` enregistre les services et déclare les routes. Un endpoint traduit la requête HTTP en commande
et ne touche jamais la base.

## CQRS

```csharp
public sealed record RequestBookingCommand(Guid TripId, decimal WeightKg, ParcelCategory Category, string Description, bool Certified)
    : ICommand<BookingDto>;

public sealed class RequestBookingHandler(...) : IRequestHandler<RequestBookingCommand, BookingDto> { ... }
```

- Médiateur maison (`ISender`), sans dépendance externe ; validation déclarative via `IValidatable` avant le handler.
- 146 commandes, 116 requêtes, un handler par requête (règle testée).
- Un endpoint se limite à la traduction HTTP : `trips.MapPost("/{id:guid}/bookings", (Guid id, BookingBody r, ISender s, CancellationToken ct) => ...)`.

## Événements

| Type | Portée | Garantie |
|---|---|---|
| Événement de domaine (`IDomainEvent`) | dans le module | traité au `SaveChangesAsync`, avant le commit |
| Événement d'intégration (`IIntegrationEvent`) | entre modules | écrit dans l'outbox dans la même transaction, distribué au moins une fois, rejoué en cas d'échec |

30 événements de domaine (levés par `User`, `Post`, `Comment`, `Trip`, `Booking`, `TripReview`, `ServiceRequest`,
`Review`, `ProviderProfile`) et 28 événements d'intégration. Un abonné doit être idempotent.
Décisions : [ADR 0002](adr/0002-evenements-entre-modules.md) et [ADR 0003](adr/0003-objets-valeur-et-evenements-de-domaine.md).

## Conventions de code

- **Un type par fichier**, nommé comme le type.
- **Le namespace suit le dossier** (racine `BeninConnect`) : `Modules/Feed/Domain/Posts/Post.cs` est dans `BeninConnect.Modules.Feed.Domain.Posts`.
  Un dossier ne porte jamais le nom d'un type (`Posts/` pour la classe `Post`).
- **Records rangés par rôle** dans des dossiers dédiés et groupés par sujet :
  `Commands/`, `Queries/`, `Dtos/`, `Requests/` (couche Api), `Events/`, `ValueObjects/` (couche Domain).
- **Un dossier par sujet** dans Application (`Conversations/`, `Bookings/`…), avec `Handlers/` et `EventHandlers/`
  quand le sujet compte plus de 5 fichiers.
- Exemple, module Messaging :

  ```
  Application/
  ├── Commands/ConversationCommands.cs        SendMessageCommand, EditMessageCommand…
  ├── Queries/ConversationQueries.cs          GetMessagesQuery…
  ├── Dtos/ConversationDtos.cs                MessageDto, ConversationSummaryDto…
  └── Conversations/
      ├── ConversationStore.cs                chargement avec contrôle d'accès
      ├── IMessagingDb.cs                     port vers la base
      └── Handlers/SendMessageHandler.cs …
  ```

- L'heure vient toujours de `TimeProvider`, jamais de `DateTime.Now` (testable).
- Commentaires XML courts : ce que fait le type et la règle qui n'est pas évidente.

## Règles d'architecture testées

27 tests, dans `server/tests/BeninConnect.Api.Tests/ArchitectureTests*.cs`. Une violation fait échouer la CI.

| Sujet | Règles |
|---|---|
| Frontières | `Every_module_has_the_five_layers`, `Modules_only_see_the_contracts_of_other_modules`, `Layers_depend_inwards_only`, `Shared_knows_no_module`, `Background_jobs_only_see_module_contracts` |
| Domaine pur | `Domain_does_not_depend_on_frameworks`, `Domain_does_not_name_outer_layers`, `Domain_does_not_parse_binary_content`, `Domain_entities_do_not_expose_mutable_collections` |
| Accès aux données | `Api_does_not_access_the_database`, `Api_does_not_call_module_contracts`, `Application_does_not_use_ef_change_tracking`, `Database_ports_only_expose_aggregate_roots`, `DbContexts_only_implement_their_database_port` |
| SOLID | `Handler_classes_handle_a_single_request`, `Classes_do_not_depend_on_request_handlers`, `Module_classes_have_at_most_seven_dependencies`, `Module_contracts_have_at_most_six_operations`, `Contract_implementations_in_infrastructure_do_not_orchestrate_use_cases`, `Static_methods_do_not_receive_database_or_bus` |
| Fiabilité | `Events_are_published_before_the_last_save`, `Modules_erasing_member_data_declare_their_member_references`, `Only_the_composition_root_reads_the_system_clock`, `SignalR_hubs_live_in_the_api_layer` |
| Organisation | `One_type_per_file`, `Records_are_not_declared_next_to_other_types`, `Namespaces_follow_folders` |

## Ajouter un cas d'usage

1. Règle métier : une méthode de l'agrégat dans `Domain/`, avec son test dans les tests de domaine.
2. `Application/Commands/<Sujet>Commands.cs` : le record de la commande (et sa validation).
3. `Application/<Sujet>/Handlers/<Action>Handler.cs` : charge l'agrégat, appelle le domaine, enregistre.
4. `Api/<Module>Module.cs` : la route, et son corps de requête dans `Api/Requests/`.
5. Test d'intégration de la route ; les règles d'architecture vérifient le reste.

## Migrations

```bash
./tools/ef-migrations.sh NomDeLaMigration Feed
```

`ProductionTests` échoue si le modèle EF change sans migration.

## Découper un module plus tard

1. Copier `Modules/<Module>` et `Shared` dans un nouveau service dont `Program.cs` n'enregistre que ce module.
2. Lui donner sa propre base : `ConnectionStrings__<Module>` est déjà lu en priorité.
3. Dans le monolithe, remplacer l'implémentation du contrat par un client HTTP ; l'outbox alimente un broker
   (RabbitMQ, Azure Service Bus) au lieu de la distribution en mémoire.
4. Retirer le module de `Host/ModuleCatalog.cs`.

## Tests sans Docker

```bash
BC_TEST_POSTGRES="Host=localhost;Username=postgres;Password=postgres" dotnet test server/tests/BeninConnect.Api.Tests
```

Utilise un PostgreSQL existant (une base neuve par exécution) au lieu de Testcontainers.
