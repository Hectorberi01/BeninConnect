# BéninConnect

Application communautaire pour les Béninois et la diaspora : fil d'actualité, communautés, événements, messagerie,
offres d'emploi, services entre membres et mise en relation voyageurs / expéditeurs de colis (« Qui part au pays ? »).

En production sur l'App Store et Google Play, site public : [monbenin.com](https://monbenin.com).

<p>
  <img src="site/img/01-home.jpg" alt="Accueil" width="220">
  <img src="site/img/03-events.jpg" alt="Événements" width="220">
  <img src="site/img/05-messages.jpg" alt="Messagerie" width="220">
</p>

**Sommaire** :
[En bref](#en-bref) ·
[Fonctionnalités](#fonctionnalités) ·
[Vue d'ensemble](#vue-densemble) ·
[Architectures et principes](#architectures-et-principes) ·
[Structure du dépôt](#structure-du-dépôt) ·
[Qualité](#qualité) ·
[Lancer en local](#lancer-en-local) ·
[Documentation](#documentation)

## En bref

| Partie | Technologies | Architecture |
|---|---|---|
| **API** (`server/`) | .NET 10, ASP.NET Core Minimal API, EF Core, PostgreSQL 17, SignalR | Monolithe modulaire : 14 modules en Clean Architecture, DDD, CQRS, outbox transactionnel |
| **Application mobile** (`mobile-flutter/`) | Flutter, Riverpod, go_router, Dio, Firebase Cloud Messaging | Clean Architecture par fonctionnalité |
| **Console d'administration** (`admin-console/`) | React 19, TypeScript, Vite, TanStack Query | Interface pilotée par les permissions de l'API |
| **Infrastructure** (`ansible/`, `.github/`) | Docker, Caddy, Ansible, GitHub Actions, stockage S3 (Cloudflare R2) | Infrastructure décrite en code, images immuables publiées sur GHCR |

## Fonctionnalités

- **Social** : publications avec photos et vidéos, hashtags, mentions, réactions, commentaires, partage par lien.
- **Communautés et événements** : communautés publiques ou privées, événements et participations.
- **Messagerie** : discussions en temps réel (SignalR), pièces jointes, messages vocaux, réactions, présence ;
  messages chiffrés en base (AES-256-GCM).
- **Emploi** : offres importées automatiquement (France Travail, Adzuna, ReliefWeb, Remotive), favoris, signalement.
- **Services** : profils de prestataires vérifiés par l'équipe, demandes de mise en relation, avis vérifiés.
- **Voyages** : trajets avec kilos disponibles, réservations, code de remise à la livraison, litiges et avis.
- **Administration** : 5 rôles, journal d'audit, modération, sauvegardes vérifiées, tâches planifiées,
  compte officiel avec rédaction assistée par IA et validation humaine.

Détail module par module : [docs/FONCTIONNALITES.md](docs/FONCTIONNALITES.md).

## Vue d'ensemble

```mermaid
flowchart LR
    App[App Flutter<br/>iOS / Android] -->|HTTPS + JWT| Caddy
    Console[Console React] -->|HTTPS + JWT admin| Caddy
    Caddy --> API[API .NET 10<br/>monolithe modulaire]
    App <-->|WebSocket SignalR| API
    API --> PG[(PostgreSQL<br/>un schéma par module)]
    API --> S3[(Stockage S3<br/>photos, vidéos, pièces jointes)]
    API --> Push[FCM / Expo Push]
    API --> Mail[Resend<br/>emails]
```

Trois clients (application mobile, console, site public) parlent à **une seule API**. Derrière elle, le code est
découpé en modules indépendants qui partagent le processus et le serveur PostgreSQL, mais pas leurs données.

## Architectures et principes

Chaque principe est décrit de la même façon : **ce que c'est**, **comment il est appliqué ici**, **où le voir**.

### 1. Monolithe modulaire

**Principe.** Un seul déployable, découpé en modules aux frontières aussi strictes que des microservices.
On garde la simplicité d'un monolithe (un déploiement, des transactions locales, pas de réseau entre services)
sans son défaut habituel : le code qui s'emmêle.

**Ici.**
- 14 modules métier : Identity, Feed, Communities, Events, Messaging, Notifications, Moderation, Jobs, Services,
  Voyages, Editorial, AppVersionManagement, Administration, Media.
- Chaque module a **son schéma PostgreSQL** (`identity`, `feed`, `voyages`…) et son `DbContext` ;
  aucune clé étrangère entre schémas, seulement des identifiants.
- Un module ne voit des autres **que leur dossier `Contracts`** : interfaces de rôle (6 opérations au plus),
  DTO et événements. Jamais leur domaine ni leur base.
- Extraire un module en service séparé demande de remplacer l'implémentation de son contrat par un client HTTP :
  le reste du code ne change pas.

**Où.** `server/src/BeninConnect.Api/Modules/`, `Host/ModuleCatalog.cs`, [docs/BACKEND_MODULAIRE.md](docs/BACKEND_MODULAIRE.md).

### 2. Clean Architecture (dans chaque module)

**Principe.** Les règles métier sont au centre et ne dépendent de rien ; les détails techniques (base, HTTP,
fichiers) sont à l'extérieur et dépendent du centre.

**Ici.** Cinq couches par module, dépendances toujours vers l'intérieur :

| Couche | Contient | Dépend de |
|---|---|---|
| `Domain` | Agrégats, entités, objets valeur, règles, événements de domaine | `Shared.Domain` uniquement, aucun framework |
| `Application` | Commandes, requêtes, handlers, ports (`IVoyagesDb`), réactions aux événements | `Domain`, `Contracts` des modules |
| `Infrastructure` | `DbContext` EF Core, migrations, implémentation du contrat, services techniques | `Application` |
| `Api` | Routes HTTP, hub SignalR, enregistrement des services | `Application` |
| `Contracts` | Ce que le module expose aux autres | rien du module |

Exemple : un endpoint de la couche `Api` ne fait que traduire la requête HTTP en commande ; il ne touche jamais
la base (règle testée).

**Où.** N'importe quel module, par exemple `Modules/Voyages/`. Détail : [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### 3. Domain-Driven Design

**Principe.** Le code reflète le vocabulaire et les règles du métier ; les règles vivent dans les objets métier,
pas dans des services techniques.

**Ici.**
- **Contextes délimités** : un module par contexte métier, avec son propre modèle. « Membre » n'a pas la même forme
  dans Messaging et dans Voyages.
- **Agrégats** : `Trip` refuse une réservation au-delà de sa capacité, `Report` refuse qu'on se signale soi-même,
  `AdminUser` interdit de retirer le dernier SuperAdmin actif. On n'écrit qu'en passant par la racine.
- **Objets valeur** immuables : `Money` (montant et devise, jamais deux devises mélangées), `Weight`,
  `EmailAddress`, `PhoneNumber`.
- **Événements de domaine** : 30 faits levés par les agrégats (`BookingDelivered`, `ProviderApproved`…),
  traités dans la même transaction.
- **Concurrence optimiste** : jeton `xmin` PostgreSQL sur les agrégats modifiés en parallèle.

**Où.** `Modules/Voyages/Domain/Trip.cs`, `Shared/Domain/`, [ADR 0003](docs/adr/0003-objets-valeur-et-evenements-de-domaine.md).

### 4. CQRS

**Principe.** Séparer les opérations qui modifient l'état (commandes) de celles qui le lisent (requêtes),
chacune avec son modèle et son chemin optimisé.

**Ici.**
- 146 commandes et 116 requêtes, chacune traitée par **un seul handler** ; médiateur maison (`ISender`),
  validation déclarative (`IValidatable`) avant le handler.
- **Écriture** : le handler charge l'agrégat, appelle une méthode du domaine, enregistre.
- **Lecture** : projection LINQ directe vers un DTO, sans suivi EF, sans passer par le domaine.

```
POST /api/trips/{id}/bookings
  → RequestBookingCommand → RequestBookingHandler → trip.RequestBooking(...) → SaveChangesAsync
GET /api/trips?from=FR&to=BJ
  → SearchTripsQuery → SearchTripsHandler → projection SQL vers TripCardDto
```

**Où.** `Shared/Application/Mediator/`, `Modules/Voyages/Application/Commands/`, `.../Bookings/Handlers/`.

### 5. Architecture événementielle et outbox transactionnel

**Principe.** Les modules se préviennent par des faits (« un membre a été supprimé ») plutôt que de s'appeler
les uns les autres. L'outbox garantit qu'aucun fait n'est perdu : il est enregistré dans la même transaction
que la donnée, puis distribué.

**Ici.**
- 28 événements d'intégration (`MemberDeleted`, `PostLiked`, `MessageSent`…) déclarés dans les `Contracts`.
- Écrits dans `outbox.messages` **dans la transaction** de l'agrégat, distribués aussitôt, rejoués avec un délai
  croissant si un abonné échoue. Les abonnés sont idempotents (livraison au moins une fois).
- Exemple : `MemberDeleted` est traité par 10 modules, chacun efface ses propres données ; une tâche nocturne
  rattrape les données orphelines.

**Où.** `Shared/Infrastructure/Outbox/`, [ADR 0002](docs/adr/0002-evenements-entre-modules.md).

### 6. SOLID

| Principe | Application concrète |
|---|---|
| **S** — responsabilité unique | Un handler par cas d'usage, un type par fichier, 7 dépendances au plus par classe (règle testée) |
| **O** — ouvert / fermé | Ajouter une cible de signalement, un export CSV ou une source d'offres = ajouter une classe (`IReportTarget`, `IAdminExport`), sans modifier l'existant |
| **L** — substitution de Liskov | Implémentations interchangeables d'un même port : `LocalMediaStorage` / `S3MediaStorage`, `ResendEmailSender` / `SmtpEmailSender`, `FcmPushSender` / `ExpoPushSender` |
| **I** — ségrégation des interfaces | Contrats découpés par rôle, 6 opérations au plus (`IMemberDirectory`, `IFeedModeration`) ; capacités séparées (`IHideableTarget`, `IDeletableTarget`) |
| **D** — inversion des dépendances | L'Application dépend de ports (`IVoyagesDb`, `IMediaStorage`, `IEventBus`, `TimeProvider`), implémentés dans l'Infrastructure |

### 7. Ports et adaptateurs

**Principe.** Le cœur de l'application définit des interfaces (ports) ; chaque technologie externe est branchée
par un adaptateur, remplaçable par configuration.

**Ici.** Stockage (disque ou S3), emails (Resend, SMTP, journal en développement), push (FCM ou Expo selon le jeton),
sources d'offres d'emploi, client LLM pour la rédaction éditoriale. Le choix se fait dans la composition,
jamais dans le code métier.

### 8. Application mobile : Clean Architecture par fonctionnalité

**Principe.** Même séparation que côté serveur, appliquée à chaque fonctionnalité de l'app.

**Ici.**
- `domain/` en Dart pur (entités, contrats de dépôt, cas d'usage), `data/` (JSON, sources distantes, dépôts),
  `presentation/` (pages, controllers Riverpod, widgets), `di/` (câblage des providers).
- **La page assemble, le controller décide** : une page lit l'état et place des widgets ; la logique est dans
  `logic/`, sans `BuildContext` ni navigation. Un widget utilisé par deux pages passe dans `shared/widgets/`.
- Navigation pilotée par la session : aucun écran ne redirige lui-même après la connexion.

**Où.** `mobile-flutter/lib/`, [mobile-flutter/docs/ARCHITECTURE.md](mobile-flutter/docs/ARCHITECTURE.md).

### 9. Console d'administration

**Principe.** L'API est la seule autorité ; l'interface ne fait qu'adapter l'affichage.

**Ici.** Comptes administrateurs distincts des membres (jetons à audience séparée), 5 rôles, 21 permissions.
La console reçoit la liste des droits de l'utilisateur et masque menus et routes ; chaque route de l'API vérifie
sa permission et chaque action est inscrite au journal d'audit.

**Où.** `admin-console/src/`, [admin-console/README.md](admin-console/README.md).

### 10. Infrastructure et livraison

**Principe.** L'infrastructure est décrite en code et chaque version est une image immuable testée.

**Ici.**
- **CI** à chaque push : build et tests de chaque partie, lint, validation Ansible et Caddy.
- **Livraison** : l'image Docker de l'API est publiée sur GHCR ; Ansible déploie sur le VPS sans rien compiler
  sur le serveur. Les secrets sont déposés à la main, jamais dans le dépôt ni dans la CI.
- **Exploitation** : sauvegardes quotidiennes vérifiées et copiées hors du serveur, 19 tâches planifiées pilotables
  depuis la console, API de revue séparée pour Apple et Google.

**Où.** `.github/workflows/`, `ansible/`, [docs/exploitation/CI_CD.md](docs/exploitation/CI_CD.md).

## Structure du dépôt

```
BeninConnect/
├── server/                       API .NET 10
│   ├── src/BeninConnect.Api/     le monolithe modulaire (détail ci-dessous)
│   ├── tests/BeninConnect.Api.Tests/
│   │                             tests unitaires, d'intégration (Testcontainers) et d'architecture
│   ├── docker-compose*.yml       développement et production (API, API de revue, sauvegardes)
│   └── Caddyfile                 HTTPS et routage (api, admin, site)
├── mobile-flutter/               application mobile des membres (détail ci-dessous)
├── admin-console/                console d'administration React (détail ci-dessous)
├── site/                         site public monbenin.com (accueil, support, confidentialité, CGU)
├── ansible/                      installation et déploiement du serveur
│   └── roles/                    common, docker, security, app, web
├── .github/workflows/            ci, deploy, publication mobile
├── docs/                         documentation, ADR, audits
├── mobile-expo/                  [historique] première app mobile React Native, remplacée par Flutter
└── src/, tests/                  [historique] prototype Avalonia ; ses modèles servent aux tests de contrat de l'API
```

### L'API : `server/src/BeninConnect.Api/`

```
BeninConnect.Api/
├── Program.cs                    composition : noyau commun, modules, tâches de fond
├── Host/                         configuration de production, démarrage de la base, données de démonstration,
│                                 environnement de revue Apple / Google
├── BackgroundJobs/               planificateur unique des 19 tâches de fond
│   ├── Scheduling/               exécution, historique, réglages
│   └── Jobs/                     une classe par tâche : clé, horaire, description
├── Shared/                       noyau commun, ne connaît aucun module
│   ├── Domain/                   objets valeur, exceptions métier, événements de domaine
│   ├── Application/              médiateur CQRS, validation, ports communs (IEventBus, IModuleDb)
│   ├── Infrastructure/           DbContext de base, outbox, JWT, hachage des mots de passe
│   └── Api/                      erreurs en ProblemDetails, utilisateur courant, IModule
└── Modules/                      14 modules, tous sur le même modèle
```

### Un module : `Modules/Voyages/`

```
Voyages/
├── Contracts/                    ce que les autres modules ont le droit de voir
│   ├── IVoyagesModule.cs         interface publique du module
│   └── VoyagesTasks.cs           clés des tâches planifiées
├── Domain/                       métier pur, aucun framework
│   ├── Trip.cs                   agrégat : capacité, statut, réservations
│   ├── Booking.cs                entité : demande → acceptation → code de remise → livraison
│   ├── VoyageEvents.cs           événements de domaine (BookingDelivered…)
│   ├── VoyageRules.cs            limites métier (kilos, prix, quotas)
│   ├── Enums/                    un enum par fichier (BookingStatus, TripStatus…)
│   └── ValueObjects/             objets valeur du module
├── Application/                  cas d'usage
│   ├── Commands/                 records des commandes, groupés par sujet
│   ├── Queries/                  records des requêtes
│   ├── Dtos/                     modèles renvoyés au client
│   ├── Abstractions/             port vers la base (IVoyagesDb) et services transverses du module
│   ├── Trips/                    un dossier par sujet
│   │   ├── TripStore.cs          chargement avec contrôle d'accès
│   │   ├── TripViews.cs          projections de lecture
│   │   └── Handlers/             un handler par commande ou requête
│   ├── Bookings/                 idem pour les réservations
│   ├── AdminVoyages/             cas d'usage de la console
│   └── Notifications/
│       └── EventHandlers/        réactions aux événements de domaine
├── Infrastructure/
│   ├── Persistence/              VoyagesDbContext (schéma voyages) et migrations
│   ├── VoyagesModuleService.cs   implémentation de IVoyagesModule
│   └── TripLifecycleTask.cs      tâche planifiée du module
└── Api/
    ├── VoyagesModule.cs          enregistrement des services et routes HTTP
    └── Requests/                 corps des requêtes HTTP
```

Conventions : **un type par fichier**, **le namespace suit le dossier**, les records sont rangés par rôle
(`Commands/`, `Queries/`, `Dtos/`, `Requests/`, `Events/`, `ValueObjects/`). Ces conventions sont vérifiées par les tests.

### L'application mobile : `mobile-flutter/lib/`

```
lib/
├── main.dart
├── app/                          MaterialApp, démarrage, routeur (redirections selon la session)
├── core/                         technique, sans écran : réseau (Dio, JWT), session, stockage sécurisé,
│                                 thème, erreurs, pagination, configuration
├── shared/
│   ├── widgets/                  TOUS les widgets partagés (95), un par fichier
│   └── models/                   petits types partagés
└── features/                     24 fonctionnalités : auth, feed, posts, messages, voyages, services…
    └── auth/
        ├── domain/               Dart pur
        │   ├── entities/         AuthSession, Registration
        │   ├── repositories/     contrat AuthRepository
        │   └── usecases/         Login, Register, VerifyEmail, ResetPassword…
        ├── data/
        │   ├── models/           JSON ↔ entités
        │   ├── datasources/      API distante, stockage local
        │   └── repositories/     AuthRepositoryImpl
        ├── di/                   providers Riverpod
        └── presentation/
            ├── controllers/      état partagé (SessionController)
            └── pages/login/
                ├── login_page.dart   assemble les widgets
                ├── logic/            controller et état de la page
                └── widgets/          widgets propres à la page
```

Les tests (`mobile-flutter/test/`) reprennent la même arborescence.

### La console : `admin-console/src/`

```
src/
├── main.tsx                      routes (chargées à la demande) et garde par permission
├── auth.tsx                      session administrateur, droits
├── layout/Shell.tsx              menu filtré par rôle
├── pages/                        un fichier par écran ; sous-dossiers services/ et voyages/
├── components/                   tableaux, modales, confirmations, notifications
└── lib/                          client API, types du contrat, permissions, formatage
```

## Qualité

| | |
|---|---|
| Règles d'architecture | 27 tests vérifient couches, frontières entre modules, SOLID et conventions, sur les sources et sur le code compilé ; aucune exception tolérée |
| Tests backend | environ 245 cas xUnit : domaine, intégration sur un vrai PostgreSQL (Testcontainers), architecture, migrations à jour |
| Tests mobile | environ 200 tests Flutter : entités, cas d'usage, dépôts, controllers, redirections |
| CI | chaque push : build et tests de chaque partie, `flutter analyze`, oxlint, `tsc`, ansible-lint, `caddy validate` |
| Décisions | consignées dans des [ADR](docs/adr) |

Audit d'architecture et limites connues : [docs/QUALITE.md](docs/QUALITE.md).

## Lancer en local

Prérequis : .NET SDK 10, Docker, Flutter 3.47 ou plus récent, Node.js 20.

```bash
# Base de données de développement
docker run -d --name beninconnect-db -p 5433:5432 \
  -e POSTGRES_USER=admin -e POSTGRES_PASSWORD=AdminTest123 -e POSTGRES_DB=beninconnect postgres:17

# API (http://localhost:5080) : migrations et données de démonstration au démarrage
dotnet run --project server/src/BeninConnect.Api

# Application mobile
cd mobile-flutter && flutter pub get && flutter run --dart-define=API_URL=http://<ip-du-poste>:5080

# Console d'administration (http://localhost:5173)
cd admin-console && npm install && npm run dev
```

| Compte de démonstration | Email | Mot de passe |
|---|---|---|
| Membre | `demo@beninconnect.test` | `Demo123!` |
| SuperAdmin (console) | `superadmin@beninconnect.test` | `Admin2026!` |

En développement, le code de vérification des emails est toujours `123456`.

```bash
dotnet test server/tests/BeninConnect.Api.Tests   # Docker requis (Testcontainers)
cd mobile-flutter && flutter test
cd admin-console && npm test
```

## Documentation

| Document | Contenu |
|---|---|
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Vue d'ensemble, parcours d'une requête, sécurité, déploiement |
| [docs/BACKEND_MODULAIRE.md](docs/BACKEND_MODULAIRE.md) | Modules, couches, CQRS, événements, conventions, règles testées |
| [docs/FONCTIONNALITES.md](docs/FONCTIONNALITES.md) | Fonctionnalités par module et écrans de la console |
| [docs/QUALITE.md](docs/QUALITE.md) | Audit Clean Architecture, SOLID, DDD, tests, limites connues |
| [docs/adr/](docs/adr) | Décisions d'architecture |
| [docs/README.md](docs/README.md) | Sommaire complet (modules, exploitation, historique) |

## Auteur

Hector ADJAKPA, développeur Full Stack C# / .NET — [hector-adjakpa.fr](https://hector-adjakpa.fr).
Projet porté par HBA Tech et Trade.
