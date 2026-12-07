# Documentation

## Comprendre le projet

| Document | Contenu |
|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Vue d'ensemble : applications, API, données, temps réel, déploiement, sécurité |
| [BACKEND_MODULAIRE.md](BACKEND_MODULAIRE.md) | Le monolithe modulaire : modules, couches, CQRS, DDD, événements, conventions, règles testées |
| [FONCTIONNALITES.md](FONCTIONNALITES.md) | Ce que fait l'application, module par module, et la console d'administration |
| [QUALITE.md](QUALITE.md) | Audit d'architecture (Clean Architecture, SOLID, DDD, tests) et limites connues |

## Décisions d'architecture (ADR)

| ADR | Décision |
|---|---|
| [0001](adr/0001-acces-aux-donnees.md) | Accès aux données : ports par module, écritures par la racine d'agrégat |
| [0002](adr/0002-evenements-entre-modules.md) | Événements entre modules : outbox transactionnel, distribution au moins une fois |
| [0003](adr/0003-objets-valeur-et-evenements-de-domaine.md) | Objets valeur et événements de domaine |

## Modules en détail

| Document | Contenu |
|---|---|
| [modules/VOYAGES.md](modules/VOYAGES.md) | « Qui part au pays ? » : parcours, règles, modération |
| [modules/CHIFFREMENT_MESSAGES.md](modules/CHIFFREMENT_MESSAGES.md) | Chiffrement AES-256-GCM des messages, rotation de clé |
| [modules/NOTIFICATIONS_PUSH.md](modules/NOTIFICATIONS_PUSH.md) | Notifications push (FCM et Expo) |
| [Editorial](../server/src/BeninConnect.Api/Modules/Editorial/README.md) | Compte officiel : collecte, rédaction assistée, validation humaine |
| [Tâches planifiées](../server/src/BeninConnect.Api/BackgroundJobs/README.md) | Catalogue des tâches de fond et planificateur |

## Clients

| Document | Contenu |
|---|---|
| [mobile-flutter/README.md](../mobile-flutter/README.md) | Application mobile : lancement, configuration |
| [mobile-flutter/docs/ARCHITECTURE.md](../mobile-flutter/docs/ARCHITECTURE.md) | Organisation du code Flutter et règles |
| [admin-console/README.md](../admin-console/README.md) | Console d'administration : rôles, droits, lancement |

## Exploitation

| Document | Contenu |
|---|---|
| [exploitation/CI_CD.md](exploitation/CI_CD.md) | Workflows GitHub Actions, déploiement |
| [exploitation/MISE_EN_PROD.md](exploitation/MISE_EN_PROD.md) | Mise en production de l'API |
| [exploitation/ENVIRONNEMENT_REVUE_APPLE.md](exploitation/ENVIRONNEMENT_REVUE_APPLE.md) | API séparée pour la revue Apple / Google |
| [ansible/README.md](../ansible/README.md) | Installation du serveur |

## Historique

- [audits/](audits/README.md) : audits de travail successifs ; la synthèse à jour est [QUALITE.md](QUALITE.md).
- [archive/](archive/README.md) : documents des versions précédentes (prototype Avalonia, déploiement Cloud Run).
