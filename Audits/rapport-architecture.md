# Rapport d'architecture — Backend BéninConnect

État au 03/12/2026, après les trois audits et les corrections du jour (`audit-architecture-backend.md`, `-2`, `-3`, `audit-solid-modules.md`).
Périmètre : `server/src/BeninConnect.Api` (environ 23 000 lignes hors migrations) et `server/tests/BeninConnect.Api.Tests`.

> **Réserve :** le build et les tests n'ont pas été relancés depuis les dernières modifications (points 2 à 6, T3, phase 4,
> étapes 1 à 4, S5, étapes SOLID 1 à 3). Les verdicts ci-dessous valent sous réserve d'un `dotnet build` et d'un `dotnet test` verts.

## 1. Synthèse

| Principe | Verdict | En une phrase |
|---|---|---|
| Clean Architecture | **Conforme** | Les dépendances vont toutes vers le centre ; Api ne fait que traduire HTTP ; aucun domaine ne voit de Contracts. |
| SOLID | **Conforme (14 modules sur 14)** | Moderation : une stratégie par cible de signalement remplace les 3 `switch`. |
| DDD | **Partiellement conforme** | Agrégats encapsulés, objets valeur, outbox transactionnelle ; mais des invariants vivent encore dans les handlers, les événements sont surtout publiés à la main et une vingtaine de publications suivent encore `SaveChangesAsync`. |

**Prochaine étape : la migration DDD (section 9).** CA4 et O2 (Moderation) sont corrigés depuis le 03/12.

## 2. Vue d'ensemble

- **Style :** monolithe modulaire .NET 10, un seul projet, déployable d'un bloc, découpable module par module.
- **Données :** PostgreSQL, un schéma par module (14, dont `outbox`), EF Core 10 (Npgsql). Chaque module peut recevoir sa propre base
  (`ConnectionStrings:<module>`), aucune clé étrangère entre modules.
- **Requêtes :** CQRS avec un médiateur maison (`ISender`, `IRequestHandler<,>`) : environ 260 handlers, une classe par cas d'usage.
- **Communication entre modules :** contrats synchrones (interfaces par rôle dans `Modules/X/Contracts`) et événements d'intégration asynchrones
  (outbox transactionnelle, environ 25 abonnés).
- **Tâches de fond :** `BackgroundJobs` (19 tâches planifiées : sauvegardes, imports d'offres, publication éditoriale, reprise de l'outbox, purges…),
  qui ne voient que les Contracts des modules.
- **Racine de composition :** `Program.cs` et `Host` (enregistrement des modules, jeu de démonstration en développement).

## 3. Structure d'un module

```
Modules/<Module>/
  Contracts       contrats publics : interfaces par rôle, DTO, événements d'intégration
  Domain          agrégats, objets valeur, règles ; aucun framework, aucune dépendance vers Application
  Application     cas d'usage (commandes, requêtes, handlers), ports (IXxxDb, IMediaFormats…), services applicatifs
  Infrastructure  DbContext et migrations, adaptateurs (S3, SMTP, Expo, API d'offres…), tâches planifiées
  Api             endpoints minimaux (HTTP ↔ ISender), hubs SignalR, pages publiques, enregistrement du module
```

**Règles de dépendance** (vérifiées à chaque `dotnet test`) :

```
Api ──▶ Application ──▶ Domain
 │           ▲             ▲
 └──▶ Infrastructure ──────┘        Contracts des autres modules : visibles depuis Application, Infrastructure, Api
Shared.Domain : partout · Shared.Application : partout sauf Domain · Shared.Infrastructure / Shared.Api : couches du même nom
```

## 4. Modules

| Module | Rôle | Schéma | Contrats publics |
|---|---|---|---|
| Identity | Comptes membres, authentification, confidentialité, blocages | `identity` | `IMemberDirectory`, `IMemberRelations`, `IOfficialAccount`, `IMemberAdministration`, `IMemberEmails` |
| Feed | Publications, commentaires, réactions, mentions | `feed` | `IFeedModeration`, `IFeedStatistics`, `IPostVisibility`, `IFeedPublishing` |
| Communities | Communautés, adhésions | `communities` | `ICommunityDirectory`, `ICommunityAdministration` |
| Events | Événements et participations | `events` | `IEventsModule` |
| Messaging | Discussions privées chiffrées, support, temps réel | `messaging` | `IMessagingModule` |
| Notifications | Notifications, push (Expo), diffusions | `notifications` | `INotificationsModule` |
| Media | Photos, vidéos, pièces jointes (disque ou S3) | — | `IMediaModule` |
| Moderation | Signalements et décisions | `moderation` | `IModerationModule` |
| Administration | Console : comptes admin, audit, bannières, exports, sauvegardes | `administration` | `IAdminSession` |
| Editorial | Veille RSS, brouillons LLM, publication du compte officiel | `editorial` | `IEditorialModule` |
| Jobs | Offres d'emploi importées (France Travail, ReliefWeb, Adzuna, Remotive) | `jobs` | `IJobsModule` |
| Services | Prestataires, offres, demandes, avis | `services` | `IServicesModule` |
| Voyages | Trajets, réservations de kilos, livraisons, litiges | `voyages` | `IVoyagesModule` |
| AppVersionManagement | Versions de l'application, campagnes de mise à jour | `app_versions` | — |

## 5. Mécanismes transverses

- **Lot d'événements par cas d'usage.** `ISender` (et `JobRunner`, et la distribution pour chaque abonné) ouvre un lot. Un événement publié
  avant `SaveChangesAsync` est écrit dans `outbox.messages` par `OutboxInterceptor` juste avant le commit, sur la même connexion :
  l'agrégat et ses événements sont enregistrés ensemble ou pas du tout. Distribution à la fin du lot ; reprise par `outbox.dispatch`
  (1, 2, 4… minutes, 10 essais) ; abonnés notés un par un (jamais rejoués). ADR 0002.
- **Événements de domaine.** Un agrégat garde ses événements dans un champ privé (`DomainEventList`) ; l'intercepteur les remet aux
  `IDomainEventHandler<T>` avant l'enregistrement, dans la même transaction. Pilote : `User.VerifyEmail` → `EmailVerified` → `MemberVerified`. ADR 0003.
- **Objets valeur partagés :** `Money` (montant + devise, jamais d'opération entre devises), `Weight`, `EmailAddress`, `PhoneNumber`. ADR 0003.
- **Ports de base :** un port `IXxxDb` par module, qui n'expose que des racines (enfants en `IQueryable`) et hérite de `IModuleDb`
  (`SaveChangesAsync`, `DiscardChanges`, `ClearTracking`) : Application ne voit jamais `DbContext` ni le suivi EF. ADR 0001.
- **Concurrence :** verrou optimiste `xmin` sur les racines ; conflit → 409.
- **Erreurs HTTP :** `DomainException` 400, `ActionNotAllowedException` 403 (règle métier), `ForbiddenException` 403 et `NotFoundException` 404
  (Application), `ConflictException` et conflit de version 409, `InfrastructureException` 503, accès non authentifié 401.
- **Réconciliation :** `identity.orphan-member-data` relance `MemberDeleted` pour les données restées dans un module (`IMemberReferences`).

## 6. Conformité par module

| Module | Clean Arch. | SOLID | DDD | Écarts restants |
|---|---|---|---|---|
| Administration | ✔ | ✔ | ◐ | Règle « son propre rôle » dans le handler ; 2 publications après enregistrement |
| AppVersionManagement | ✔ | ✔ | ✔ | — |
| Communities | ✔ | ✔ | ◐ | 1 publication après enregistrement |
| Editorial | ✔ | ✔ | ✔ | — |
| Events | ✔ | ✔ | ◐ | 1 publication après enregistrement |
| Feed | ✔ | ✔ | ◐ | 2 publications après enregistrement ; suppression → `ImagesReleased` publié à la main |
| Identity | ✔ | ✔ | ◐ | « Se bloquer soi-même » refusé dans le handler |
| Jobs | ✔ | ✔ | ✔ | — |
| Media | ✔ | ✔ | ✔ | Module technique, sans agrégat |
| Messaging | ✔ | ✔ | ◐ | 3 publications après enregistrement |
| Moderation | ✔ | ✔ | ✘ | Domaine anémique : état du signalement et auto-signalement vérifiés dans les handlers, décision en texte |
| Notifications | ✔ | ✔ | ✔ | — |
| Services | ✔ | ✔ | ◐ | Invariants de profil et de justificatif dans les handlers ; 3 publications après enregistrement |
| Voyages | ✔ | ✔ | ◐ | Messages du code de remise calculés dans le handler ; 10 publications après enregistrement (notifications de réservation) |

Règles laissées volontairement dans Application : celles qui portent sur un ensemble d'agrégats (limites par jour, unicité, plafonds,
« au moins un SuperAdmin actif ») ; elles demandent une requête, leurs constantes viennent du domaine.

## 7. Garde-fous automatiques (21 règles, aucun écart toléré)

Sur les sources (`ArchitectureTests.cs`) :
`Every_module_has_the_five_layers`, `Modules_only_see_the_contracts_of_other_modules`, `Layers_depend_inwards_only`,
`Domain_does_not_depend_on_frameworks`, `Shared_knows_no_module`, `Background_jobs_only_see_module_contracts`,
`Modules_erasing_member_data_declare_their_member_references`, `Application_does_not_use_ef_change_tracking`.

Sur le code compilé (`ArchitectureTests.Compiled.cs`) :
`Api_does_not_access_the_database`, `Api_does_not_call_module_contracts`, `SignalR_hubs_live_in_the_api_layer`,
`Domain_entities_do_not_expose_mutable_collections`, `Domain_does_not_parse_binary_content`, `Database_ports_only_expose_aggregate_roots`,
`DbContexts_only_implement_their_database_port`, `Contract_implementations_in_infrastructure_do_not_orchestrate_use_cases`,
`Module_contracts_have_at_most_six_operations`, `Handler_classes_handle_a_single_request`, `Classes_do_not_depend_on_request_handlers`,
`Static_methods_do_not_receive_database_or_bus`, `Module_classes_have_at_most_seven_dependencies`.

Plus `ProductionTests` (aucun changement de modèle sans migration) et les tests d'intégration sur PostgreSQL (Testcontainers) :
44 fichiers de tests, environ 200 cas.

## 8. Décisions et exceptions acceptées

| Décision | Où | Pourquoi |
|---|---|---|
| EF Core dans Application (ports `IXxxDb` avec `DbSet`) | ADR 0001 | Pas de repository par entité : requêtes riches sans couche de traduction ; le domaine reste pur. |
| Un schéma `outbox` commun plutôt qu'une table par module | ADR 0002 | L'émetteur d'un événement n'est pas toujours le module qui le déclare ; transaction commune tant que la base est partagée. |
| Objets valeur sans changement de colonnes | ADR 0003 | Bénéfice immédiat sans migration ; `Money` stocké en type complexe avec le wallet. |
| Repositories et identifiants typés reportés | ADR 0003 | À introduire avec le wallet et les nouveaux modules. |
| `Host` connaît tous les modules | — | Racine de composition et jeu de démonstration (développement uniquement). |
| Localisation de services dans les tâches de fond | — | Un scope par unité de travail, schéma attendu d'un service hébergé. |

## 9. Feuille de route

| # | Étape | Contenu | Effort |
|---|---|---|---|
| 1 | DDD — Moderation | `Report` responsable de son état et de l'auto-signalement ; décision en enum. (Stratégie par cible et enum de cible dans le domaine : faits le 03/12.) | 0,5 j |
| 2 | DDD — invariants vers les agrégats | `Block.Create`, `AdminUser` (son propre rôle), `ProviderProfile` / justificatif (Services), résultat de `Booking.TryDeliver`. | 1 j |
| 3 | DDD — publications atomiques | Les ~20 publications encore après `SaveChangesAsync` passent avant, ou par un événement de domaine ; règle automatique qui les compte. | 1 j |
| 4 | DDD — événements de domaine | `Booking`, `ServiceRequest`, `Post` lèvent leurs événements ; les handlers n'appellent plus `Notify` / `PublishAsync`. | 2 à 3 j |
| 5 | Avec le wallet | `Money` en type complexe EF, repository de l'agrégat `Wallet`, identifiants typés. | — |
| — | Optionnel | Un jeu de démonstration par module (`DemoDataSeeder`, 11 dépendances). | 0,5 j |

**À faire tout de suite :** relancer build et tests ; supprimer `Shared/Infrastructure/InMemoryEventBus.cs` (inutilisé) ; commiter.

## 10. Historique des corrections du 03/12/2026

- **Phases 0 à 2 :** médias libérés par la modération, réconciliation des comptes supprimés, faille `verify-email`, règles d'architecture,
  endpoints via Application, verrou `xmin`, outbox.
- **Phase 3 :** 36 classes de handlers découpées en une classe par cas d'usage, helpers statiques injectés, collections du domaine en lecture seule,
  T12 (statistiques), lecture des fichiers hors du domaine, exceptions d'Application, `ChatHub` dans Api, outbox dans la transaction du module, T3.
- **Phase 4 (lancée) :** objets valeur, événements de domaine (pilote).
- **Clean Architecture / SOLID :** `IModuleDb` (plus de cast vers `DbContext`), trois endpoints ramenés à de la traduction HTTP, contrats découpés par rôle
  (Identity, Feed, Communities), 16 classes « fourre-tout » découpées (chargement / affichage / diffusion), exports admin en stratégies,
  pipeline média choisi par la configuration.
- **Moderation :** enum de cible dans le domaine (CA4), une stratégie par cible de signalement (O2), règle Domain → Contracts interdite.
