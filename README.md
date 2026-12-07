# BéninConnect

Application communautaire pour les Béninois et la diaspora : fil d'actualité, communautés, événements, messagerie,
offres d'emploi, services entre membres et mise en relation voyageurs / expéditeurs de colis (« Qui part au pays ? »).

En production sur l'App Store et Google Play, site public : [monbenin.com](https://monbenin.com).

<p>
  <img src="site/img/01-home.jpg" alt="Accueil" width="220">
  <img src="site/img/03-events.jpg" alt="Événements" width="220">
  <img src="site/img/05-messages.jpg" alt="Messagerie" width="220">
</p>

## En bref

| Partie | Technologies | Architecture |
|---|---|---|
| **API** (`server/`) | .NET 10, ASP.NET Core Minimal API, EF Core, PostgreSQL 17, SignalR | Monolithe modulaire : 14 modules en Clean Architecture, CQRS, DDD, outbox transactionnel |
| **Application mobile** (`mobile-flutter/`) | Flutter, Riverpod, go_router, Dio, Firebase Cloud Messaging | Clean Architecture par fonctionnalité (domain / data / presentation) |
| **Console d'administration** (`admin-console/`) | React 19, TypeScript, Vite, TanStack Query | Écrans pilotés par les permissions renvoyées par l'API |
| **Infrastructure** (`ansible/`, `.github/`) | Docker, Caddy, Ansible, GitHub Actions, stockage S3 compatible (Cloudflare R2) | Images publiées sur GHCR, déploiement sur VPS sans build sur le serveur |

## Fonctionnalités

- **Social** : publications avec photos et vidéos, hashtags, mentions, réactions, commentaires, partage par lien.
- **Communautés et événements** : communautés publiques ou privées (demande d'adhésion), événements et participations.
- **Messagerie** : discussions en temps réel (SignalR), pièces jointes, messages vocaux, réactions, présence ;
  messages chiffrés en base (AES-256-GCM).
- **Emploi** : offres importées automatiquement (France Travail, Adzuna, ReliefWeb, Remotive), favoris, signalement.
- **Services** : profils de prestataires vérifiés par l'équipe, demandes de mise en relation, avis vérifiés.
- **Voyages** : trajets avec kilos disponibles, réservations, code de remise à la livraison, litiges et avis.
- **Administration** : 5 rôles, journal d'audit, modération, sauvegardes vérifiées, tâches planifiées, compte officiel éditorial.

Détail : [docs/FONCTIONNALITES.md](docs/FONCTIONNALITES.md).

## Architecture

```mermaid
flowchart LR
    App[App Flutter<br/>iOS / Android] -->|HTTPS + JWT| Caddy
    Console[Console React] -->|HTTPS + JWT admin| Caddy
    Caddy --> API[API .NET 10<br/>monolithe modulaire]
    App <-->|WebSocket| API
    API --> PG[(PostgreSQL<br/>un schéma par module)]
    API --> S3[(Stockage S3<br/>photos, vidéos, pièces jointes)]
    API --> Push[FCM / Expo Push]
    API --> Mail[Resend<br/>emails]
```

Le backend est un **seul déployable** découpé en 14 modules indépendants. Chaque module a ses 5 couches
(`Contracts`, `Domain`, `Application`, `Infrastructure`, `Api`), son schéma PostgreSQL, et ne voit des autres
modules que leurs `Contracts`. Un module peut ainsi devenir un service séparé sans réécriture.

```
Modules/Messaging/
├── Contracts/        interface publique du module, DTO et événements d'intégration
├── Domain/           Conversation, Message… : règles métier, aucun framework
├── Application/      commandes, requêtes et leurs handlers (CQRS), ports
├── Infrastructure/   EF Core, chiffrement, temps réel, implémentation du contrat
└── Api/              routes HTTP et hub SignalR
```

Points clés :
- **CQRS** avec un médiateur maison : 146 commandes, 116 requêtes, un handler par cas d'usage.
- **DDD** : agrégats qui protègent leurs invariants, objets valeur (`Money`, `Weight`, `EmailAddress`, `PhoneNumber`),
  30 événements de domaine levés par les agrégats.
- **Outbox transactionnel** : un événement entre modules est écrit dans la même transaction que la donnée,
  puis distribué et rejoué en cas d'échec.
- **Règles d'architecture testées** : 26 tests vérifient les dépendances entre couches et modules, sur les sources
  et sur le code compilé.

Détail : [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) et [docs/BACKEND_MODULAIRE.md](docs/BACKEND_MODULAIRE.md).

## Qualité

| | |
|---|---|
| Tests backend | environ 240 cas xUnit : domaine, intégration sur un vrai PostgreSQL (Testcontainers), architecture, migrations |
| Tests mobile | environ 200 tests Flutter : entités, cas d'usage, dépôts, controllers, redirections |
| CI | chaque push : build et tests de chaque partie, lint, validation Ansible et Caddy, images Docker sur `main` |
| Décisions | consignées dans des [ADR](docs/adr) |

Synthèse de l'audit d'architecture (Clean Architecture, SOLID, DDD, tests) : [docs/QUALITE.md](docs/QUALITE.md).

## Organisation du dépôt

| Dossier | Contenu | État |
|---|---|---|
| `server/` | API .NET 10 et ses tests | actif |
| `mobile-flutter/` | application mobile Flutter | actif |
| `admin-console/` | console d'administration React | actif |
| `site/` | site public monbenin.com (HTML statique) | actif |
| `ansible/`, `.github/workflows/` | installation du serveur, CI/CD | actif |
| `docs/` | documentation, ADR, audits | actif |
| `mobile-expo/` | première application mobile, React Native / Expo, remplacée par Flutter | historique |
| `src/`, `tests/`, `BeninConnect.sln` | prototype Avalonia, données fictives ; ses modèles servent aux tests de contrat de l'API | historique |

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

Tests :

```bash
dotnet test server/tests/BeninConnect.Api.Tests   # Docker requis (Testcontainers)
cd mobile-flutter && flutter test
cd admin-console && npm test
```

## Documentation

Sommaire complet : [docs/README.md](docs/README.md).

## Auteur

Hector ADJAKPA, développeur Full Stack C# / .NET — [hector-adjakpa.fr](https://hector-adjakpa.fr).
Projet porté par HBA Tech et Trade.
