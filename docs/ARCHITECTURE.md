# Architecture

## Vue d'ensemble

```mermaid
flowchart TB
    subgraph Clients
        App[App mobile Flutter<br/>iOS / Android]
        Console[Console d'administration<br/>React]
        Site[Site public<br/>HTML statique]
    end

    subgraph VPS[Serveur de production]
        Caddy[Caddy<br/>HTTPS, reverse proxy]
        API[API .NET 10<br/>conteneur Docker]
        Review[API de revue<br/>Apple / Google]
    end

    PG[(PostgreSQL 17)]
    S3[(Stockage S3<br/>Cloudflare R2)]
    FCM[FCM / Expo Push]
    Mail[Resend]
    Sources[Sources d'offres d'emploi<br/>flux RSS éditoriaux]

    App --> Caddy
    Console --> Caddy
    Site --- Caddy
    Caddy --> API
    Caddy --> Review
    API --> PG
    API --> S3
    API --> FCM
    API --> Mail
    API --> Sources
```

| Élément | Rôle |
|---|---|
| **App Flutter** | Application des membres. Clean Architecture par fonctionnalité ([détail](../mobile-flutter/docs/ARCHITECTURE.md)). |
| **Console React** | Équipe BéninConnect : modération, membres, contenus, sauvegardes, tâches planifiées. Comptes distincts des membres. |
| **API** | Un seul déployable, découpé en 14 modules ([détail](BACKEND_MODULAIRE.md)). Sert aussi les pages de partage des publications. |
| **API de revue** | Même image, base séparée remise à zéro chaque nuit, pour les relecteurs Apple et Google ([détail](exploitation/ENVIRONNEMENT_REVUE_APPLE.md)). |
| **PostgreSQL** | Une base, un schéma par module, aucune clé étrangère entre schémas. |
| **Stockage S3** | Zone publique (photos et vidéos des publications) et zone privée (pièces jointes des discussions, jamais servies directement). Disque local en développement. |

## Une requête de bout en bout

```mermaid
sequenceDiagram
    participant App as App Flutter
    participant Api as Endpoint (couche Api)
    participant Med as Médiateur
    participant H as Handler (Application)
    participant Agg as Agrégat (Domain)
    participant Db as DbContext du module

    App->>Api: POST /api/trips/{id}/bookings
    Api->>Med: RequestBookingCommand
    Med->>Med: validation si la commande la déclare
    Med->>H: Handle
    H->>Db: charge l'agrégat Trip
    H->>Agg: trip.RequestBooking(...)
    Agg-->>Agg: vérifie les règles, lève BookingRequested
    H->>Db: SaveChangesAsync
    Db->>Db: événements de domaine traités,<br/>événements d'intégration écrits dans l'outbox,<br/>même transaction
    Db-->>App: 200 + DTO
    Db->>Db: distribution de l'outbox aux autres modules<br/>(notification au voyageur)
```

- L'endpoint ne fait que traduire HTTP : il n'accède jamais à la base (règle testée).
- La règle métier vit dans l'agrégat ; le handler orchestre.
- Les autres modules réagissent par événements, jamais par appel direct à leur base.

## Communication entre modules

| Besoin | Mécanisme | Exemple |
|---|---|---|
| Lire ou agir tout de suite | Interface du `Contracts` d'un module, 6 opérations au plus | `IMemberDirectory.GetNamesAsync` |
| Annoncer un fait | Événement d'intégration via l'outbox, au moins une fois | `MemberDeleted` : chaque module efface les données du membre |
| Réagir dans le même module | Événement de domaine levé par l'agrégat | `BookingDelivered` : notification au voyageur |

Décisions : [ADR 0002](adr/0002-evenements-entre-modules.md), [ADR 0003](adr/0003-objets-valeur-et-evenements-de-domaine.md).

## Temps réel et notifications

- **Messagerie** : hub SignalR `/hubs/chat` (nouveaux messages, lecture, saisie en cours, présence).
  La présence est gardée en mémoire : une seule instance de l'API tant qu'aucun backplane (Redis) n'est ajouté.
- **Push** : file d'envoi en arrière-plan ; jetons Firebase envoyés à FCM HTTP v1, jetons Expo au service d'Expo
  ([détail](modules/NOTIFICATIONS_PUSH.md)).
- **Tâches planifiées** : un planificateur unique lance 19 tâches (sauvegardes, import d'offres, purges, relances,
  outbox), pilotables depuis la console ([catalogue](../server/src/BeninConnect.Api/BackgroundJobs/README.md)).

## Sécurité

- **Deux publics de jetons JWT** : un jeton de membre n'est jamais accepté par la console, et inversement.
  Un membre suspendu ou un administrateur désactivé est refusé dès la requête suivante.
- **Mots de passe** : PBKDF2. Codes de vérification par email, limitation de débit sur l'authentification et les envois de fichiers.
- **Messages chiffrés en base** (AES-256-GCM, rotation de clé) : une copie de la base ou d'une sauvegarde ne montre
  aucun message en clair ([détail](modules/CHIFFREMENT_MESSAGES.md)).
- **Pièces jointes privées** : servies seulement aux participants de la discussion, ou par un lien signé de courte durée.
- **Démarrage refusé** en production si la configuration n'est pas sûre (clé JWT courte, connexion à la base non chiffrée,
  clé de chiffrement absente).
- **Journal d'audit** de chaque action de la console ; permissions vérifiées par l'API, la console ne fait qu'adapter ses menus.

## Données

- Un `DbContext` et un schéma PostgreSQL par module (`identity`, `feed`, `messaging`…), migrations par module,
  appliquées au démarrage ou par `--migrate`.
- Jeton de concurrence (`xmin`) sur les agrégats modifiés en parallèle.
- Sauvegardes : `pg_dump` quotidien, rotation, copie distante sur S3, vérification hebdomadaire de la dernière sauvegarde.

## Déploiement

```mermaid
flowchart LR
    Push[push sur main] --> CI[CI GitHub Actions<br/>tests de chaque partie]
    CI --> GHCR[Image Docker<br/>publiée sur GHCR]
    GHCR --> Deploy[Workflow Deploy<br/>Ansible]
    Deploy --> VPS[VPS : docker compose pull,<br/>Caddy, site, console]
```

- Le serveur télécharge l'image : rien n'est compilé en production.
- Les secrets (`.env`) sont déposés à la main sur le serveur, jamais par la CI ni par Ansible.
- Détail : [CI_CD.md](exploitation/CI_CD.md), [MISE_EN_PROD.md](exploitation/MISE_EN_PROD.md), [ansible/README.md](../ansible/README.md).
