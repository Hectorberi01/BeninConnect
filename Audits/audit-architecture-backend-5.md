# Audit Clean Architecture et SOLID — n° 5

Date : 03/12/2026, après les corrections du soir (Moderation, `AbandonAsync`, arrondi de `Money`).
État : build vert, **243 tests verts**, dont les 21 règles d'architecture.
Méthode : mesures par script sur les sources des 14 modules, de `Shared`, `Host` et `BackgroundJobs`, puis lecture de chaque point relevé.
Par rapport à l'audit n° 4, cinq vérifications sont ajoutées : refus d'opération dans une implémentation (Liskov), horloge système (inversion
des dépendances), localisation de services, logique dans les endpoints, tables statiques modifiables.

## 1. Synthèse

| Principe | Verdict | En une phrase |
|---|---|---|
| Clean Architecture | **Conforme (14/14)** | Toutes les dépendances vont vers le centre ; les endpoints ne font que traduire HTTP. |
| SOLID | **Conforme (14/14) après correction** ; 11/14 au moment de l'audit | Les stratégies de cible de Moderation refusent 5 opérations sur 20 (Liskov / ségrégation) ; 8 lectures de l'horloge système dans Jobs et Media. |

**Conclusion : Clean Architecture terminée. SOLID terminé après les corrections L1 et D1 du 03/12 (section 6) : plus aucune
correction d'architecture n'est à prévoir avant le DDD.**

## 2. Clean Architecture

| Vérification | Résultat |
|---|---|
| Couches d'un module : Contracts ← Domain ← Application ← Infrastructure ← Api | 0 référence vers l'extérieur |
| Domain → Contracts (y compris du même module) | 0 ; règle `Layers_depend_inwards_only` durcie et verte |
| Module → autre chose que les Contracts d'un autre module | 0 |
| Application → `Shared.Infrastructure`, ASP.NET, HTTP, Npgsql, AWS | 0 |
| Domain → frameworks | 0 (`System.Net.WebUtility` dans `Jobs/Domain/JobText.cs` : décodage HTML pur) |
| Api → base de données | 0 |
| Endpoints : 18 fichiers Api | Chaque endpoint envoie une requête à `ISender`, sauf les deux cas acceptés ci-dessous |
| Localisation de services (`GetRequiredService`, `CreateScope`) | Uniquement dans la racine de composition, le médiateur, l'outbox et les tâches de fond (un scope par unité de travail) |

Exceptions acceptées :
- **Relais S3 de `Media/Api`** : lit le port `IMediaStorage` et gère les en-têtes `Range`, les redirections et le relais HEIC. C'est du
  transport de fichiers (comme les fichiers statiques), sans règle métier ; inactif en stockage local.
- **Endpoints de développement** (`reset-demo`, `demo-reply`) : déclarés seulement en développement.
- **Contracts → `Shared.Application`** (6 fichiers) : pour `IIntegrationEvent`, qui fait partie du contrat publié.
- **Démarrage** : `RuntimeInfo` lit l'heure de démarrage dans la racine de composition ; le compte SuperAdmin initial est créé au démarrage
  par `AdminInfrastructure`.

## 3. SOLID

| Principe | Mesure | Résultat |
|---|---|---|
| S | Plus grosse classe d'Application : `FeedModuleService` (125 lignes) ; dépendances par classe ≤ 7 (8 classes à 7) ; seul `DemoDataSeeder` (Host, développement) en a 11 | ✔ |
| O | 23 `switch` dans Application : 10 filtres de requête, 5 cibles de signalement internes (Services, Voyages), le reste en traduction d'une valeur | ✔ ; aucun `switch` sur un élément d'un autre module |
| L | Tests de type concret sur un port : 0. `NotImplementedException` / `NotSupportedException` : 0. Opérations refusées par une implémentation : **5** | ◐ (L1) |
| I | Contrats de module ≤ 6 opérations ; interfaces internes ≤ 6 (`IBackupStore`, `IMediaStorage`) | ◐ (L1, même cause) |
| D | Casts vers un type concret : 0. Horloge système hors racine de composition : **8** | ◐ (D1) |

### L1 — `IReportTarget` impose des opérations que certaines cibles refusent (Moderation)

Introduit le 03/12 avec la correction O2. Chaque cible implémente les 5 opérations, mais :

| Cible | Refuse |
|---|---|
| `CommentReportTarget` | `HideAsync` |
| `MemberReportTarget` | `HideAsync`, `DeleteAsync` |
| `CommunityReportTarget` | `HideAsync`, `MemberToSuspendAsync` |

Le comportement est correct (mêmes messages qu'avant), mais l'interface promet ce que 3 implémentations sur 4 ne tiennent pas.

**Correction** : interface de base `IReportTarget` (type, propriétaire, aperçus) et trois capacités, implémentées seulement par les cibles qui les ont :

| Capacité | Implémentée par | Refus (message actuel) |
|---|---|---|
| `IHideableTarget` | Post | « Seule une publication peut être masquée. » |
| `IDeletableTarget` | Post, Comment, Community | « Un membre se suspend, il ne se supprime pas. » |
| `ISuspendableTarget` | Post, Comment, User | « Une communauté ne peut pas être suspendue. » |

`ReportTargets` renvoie la capacité demandée ou lève le refus : il n'y a plus de méthode qui lève par principe. Un test vérifie que chaque
type de cible a sa stratégie de base. Effort : 0,25 j.

### D1 — Horloge système dans les adaptateurs (Jobs, Media)

Le reste du code reçoit `TimeProvider` ; ces adaptateurs lisent `DateTimeOffset.UtcNow` directement, donc une date ne peut pas être
fixée dans les tests d'import.

| Fichier | Lectures |
|---|---|
| `Jobs/Infrastructure/Sources/ReliefWebSource.cs` | 3 |
| `Jobs/Infrastructure/Sources/RemotiveSource.cs` | 2 |
| `Jobs/Infrastructure/Sources/FranceTravailSource.cs` | 1 |
| `Jobs/Infrastructure/Sources/AdzunaSource.cs` | 1 |
| `Media/Infrastructure/S3MediaStorage.cs` | 1 (date de secours d'un fichier sans date) |

**Correction** : injecter `TimeProvider` dans ces 5 classes, puis ajouter une règle sur les sources qui interdit `DateTime.Now` /
`DateTimeOffset.UtcNow` dans `Modules` et `Shared`, hors couche Api (racine de composition). Effort : 0,25 j.

### À surveiller (inchangé depuis l'audit n° 4)

| # | Constat | Quand agir |
|---|---|---|
| W1 | `switch` sur les cibles de signalement de Services (2) et Voyages (3) : ensembles fermés d'agrégats du module. | Une 4ᵉ cible : même stratégie que Moderation. |
| W2 | 8 classes à 7 dépendances, la limite de la règle. | Toute dépendance de plus impose un découpage. |
| W3 | `FeedModuleService` (4 rôles) et `IdentityModuleService` (5 rôles). | Un rôle au-delà de ~60 lignes : le sortir. |

## 4. Module par module

| Module | Clean Arch. | SOLID | Écarts |
|---|---|---|---|
| Administration | ✔ | ✔ | — |
| AppVersionManagement | ✔ | ✔ | — |
| Communities | ✔ | ✔ | — |
| Editorial | ✔ | ✔ | — |
| Events | ✔ | ✔ | — |
| Feed | ✔ | ✔ | — (W3) |
| Identity | ✔ | ✔ | — (W3) |
| Jobs | ✔ | ✔ | — (D1 corrigé) |
| Media | ✔ | ✔ | — (D1 corrigé) ; relais S3 accepté |
| Messaging | ✔ | ✔ | — |
| Moderation | ✔ | ✔ | — (L1 corrigé) |
| Notifications | ✔ | ✔ | — |
| Services | ✔ | ✔ | — (W1) |
| Voyages | ✔ | ✔ | — (W1) |
| Shared / Host / BackgroundJobs | ✔ | ✔ | `DemoDataSeeder` à 11 dépendances (développement, optionnel) |

Clean Architecture : **14/14**. SOLID : **14/14** depuis les corrections du 03/12 (voir Suivi). Avant : 11/14.

## 5. Ordre de correction

| Étape | Contenu | Effort |
|---|---|---|
| 1 | **L1** : `IReportTarget` réduit à la base, plus `IHideableTarget`, `IDeletableTarget` et `ISuspendableTarget`. | 0,25 j |
| 2 | **D1** : `TimeProvider` dans 4 sources d'emploi et `S3MediaStorage` ; règle automatique contre l'horloge système. | 0,25 j |
| — | Ménage : supprimer `Shared/Infrastructure/InMemoryEventBus.cs` (plus référencé). | — |

Après ces deux étapes : Clean Architecture et SOLID à 14/14. La suite est la migration DDD (audit n° 4, section 7).

## 6. Suivi

- **L1 fait (03/12)** : `IReportTarget` ne garde que type, propriétaire et aperçus ; `IHideableTarget` (Post), `IDeletableTarget` (Post, Comment,
  Community) et `ISuspendableTarget` (Post, Comment, User). `ReportTargets.Hideable / Deletable / Suspendable` renvoie la capacité ou le refus
  (mêmes messages). Plus aucune méthode qui lève par principe. Test `Each_target_has_the_expected_capabilities` (4 cas).
- **D1 fait (03/12)** : `TimeProvider` injecté dans `ReliefWebSource`, `RemotiveSource`, `AdzunaSource` (`FranceTravailSource` l'avait déjà) ;
  les `Map` statiques reçoivent la date de secours (`JobsUnitTests` passe une date fixe). `S3MediaStorage` reçoit `TimeProvider` par sa
  fabrique (enregistrement par fabrique dans `MediaModule`). Règle `Only_the_composition_root_reads_the_system_clock` : 22 règles.
- Reste : supprimer `Shared/Infrastructure/InMemoryEventBus.cs`.
- **Écart relevé pendant le DDD (03/12)** : `Feed/Domain/Post.cs` citait `Contracts.FeedLimits.PostMaxLength` par un nom relatif, invisible pour
  la règle sur les `using`. Corrigé (`Post.MaxLength = 2000`, égalité avec le contrat vérifiée par `Post_length_matches_the_feed_contract`) ;
  nouvelle règle `Domain_does_not_name_outer_layers` (noms relatifs `Contracts.`, `Application.`, `Infrastructure.`, `Api.` dans le domaine).
