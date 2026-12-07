# Audit d'architecture du backend — 2e passage (03/12/2026)

Périmètre : `server/src/BeninConnect.Api`, 14 modules, après les phases 0 à 4 du premier audit.
Méthode : lecture du code et contrôles automatiques sur les sources (dépendances entre couches, helpers statiques,
nombre de dépendances par classe, règles métier hors du domaine, publications d'événements, setters publics).

**Réserve :** le build et les tests n'ont pas encore été relancés depuis les points 2 à 6, T3 et la phase 4.
Le verdict suppose que `dotnet build` et `dotnet test` sont verts.

## 1. Verdict

| Principe | Verdict | Résumé |
|---|---|---|
| Clean Architecture | **Conforme** | Aucune dépendance interdite entre couches ni entre modules (hors Contracts). Exception documentée : EF Core dans Application via les ports `IXxxDb` (ADR 0001). |
| SOLID | **Conforme** (corrigé le 03/12) | Plus aucune méthode statique avec accès base ou bus, plus aucun handler qui en appelle un autre, 7 dépendances au plus par classe : trois règles automatiques le garantissent. |
| DDD | **Pas encore conforme** | Des invariants restent dans les handlers ; les événements sont surtout publiés à la main, et 17 publications restent après `SaveChangesAsync`. |

**Conclusion : on ne peut pas encore arrêter les modifications d'architecture.** Les écarts restants sont petits et
localisés (DDD surtout) ; l'ordre de correction est en section 4. Après ces corrections, l'architecture pourra être considérée comme stable.

## 2. Ce qui est désormais acquis (contrôlé sur tout le code)

- **Dépendances** : Domain ne voit ni Application, ni Infrastructure, ni Api, ni `Shared.Application`, ni aucun framework `Microsoft.*` ;
  Application ne voit ni Infrastructure ni Api ; Infrastructure ne voit pas Api ; aucun module ne voit autre chose que les Contracts des autres.
- **Api** : passe par `ISender`, aucun accès base ; les hubs SignalR sont dans Api.
- **Domaine encapsulé** : aucun setter public, aucun constructeur public sans paramètre, aucune collection modifiable exposée,
  aucun accès binaire (fichiers) dans le domaine ; les ports `IXxxDb` n'exposent que des racines.
- **SRP** : une classe par cas d'usage (aucune classe n'implémente deux handlers) ; plus d'`ISender` dans les handlers.
- **Événements** : outbox écrite dans la transaction du module quand l'événement est publié avant l'enregistrement.
- **Garde-fous** : 18 règles d'architecture vérifiées à chaque `dotnet test` (listes d'écarts toutes vides).

## 3. Module par module

Légende : ✔ conforme · ◐ écarts mineurs · ✘ à corriger

| Module | Clean Arch. | SOLID | DDD | Écarts restants |
|---|---|---|---|---|
| Administration | ✔ | ✔ | ◐ | « Pas de changement de son propre rôle » vérifié dans le handler (`AdminAccounts`) au lieu d'`AdminUser` ; 2 publications après enregistrement (`AdminBanners`). |
| AppVersionManagement | ✔ | ✔ | ✔ | — (`ReleaseCatalog` injecté) |
| Communities | ✔ | ✔ | ◐ | 1 publication après enregistrement (`MemberCleanup`, couvertures). |
| Editorial | ✔ | ✔ | ✔ | — (`EditorialCollector`, `EditorialDrafter`, `EditorialPublisher`) |
| Events | ✔ | ✔ | ◐ | 1 publication après enregistrement (`MemberCleanup`). |
| Feed | ✔ | ✔ | ◐ | 2 publications après enregistrement ; 11 publications à la main (suppression de publication → `ImagesReleased` : candidat événement de domaine). |
| Identity | ✔ | ✔ | ◐ | « Se bloquer soi-même » refusé dans le handler (`Blocks`) au lieu du domaine. Pilote des événements de domaine en place. |
| Jobs | ✔ | ✔ | ✔ | — |
| Media | ✔ | ✔ | ✔ | Module technique (pas d'agrégat) : règles de nommage et de taille dans le domaine, lecture des formats en Infrastructure. |
| Messaging | ✔ | ✔ | ◐ | 3 publications après enregistrement (notifieur temps réel entre les deux). |
| Moderation | ✔ | ✔ | **✘** | Domaine anémique : « signalement déjà traité » contrôlé dans le handler avant `Report.Close` ; « signaler son propre contenu » refusé dans le handler ; décision en texte libre (`"dismiss"`, `"hide"`…) au lieu d'un enum du domaine. |
| Notifications | ✔ | ✔ | ✔ | — (module simple, sans invariant complexe) |
| Services | ✔ | ✔ | ◐ | Invariants dans `ProviderSelf` : profil suspendu, justificatif validé non supprimable ; 3 publications après enregistrement ; 10 publications à la main. |
| Voyages | ✔ | ✔ | ◐ | Messages du code de remise (essais restants, blocage) calculés dans le handler ; 5 publications après enregistrement ; notifications de réservation envoyées par les handlers (candidat événements de domaine). |

### Règles laissées volontairement dans Application

Les règles qui portent sur un **ensemble** d'agrégats demandent une requête et restent dans les handlers :
limites par jour (demandes, trajets, réservations), unicité (email, nom de communauté, avis déjà laissé),
plafonds (bannières, publications épinglées, offres, justificatifs en attente), « au moins un SuperAdmin actif ».
Les constantes et messages viennent du domaine (`VoyageRules`, `Post.MaxPinned`, `BannerRules`…). Ce n'est pas un écart.

## 4. Ordre de correction proposé

| # | Correction | Modules | Effort | Pourquoi dans cet ordre |
|---|---|---|---|---|
| 1 | **Moderation : rendre le domaine responsable.** `Report.EnsureOpen()` appelé avant les effets ; `Report.Create` reçoit le propriétaire du contenu et refuse l'auto-signalement ; décision en enum `ReportDecision`. | Moderation | 0,5 j | Seul module marqué ✘. |
| 2 | **Invariants des handlers → agrégats.** `Block.Create` (soi-même), `AdminUser.Update(by)` (son propre rôle), `ProviderProfile.EnsureActive()`, `ProviderDocument.EnsureDeletable()`, résultat de `Booking.TryDeliver` porteur du message (essais restants, blocage). | Identity, Administration, Services, Voyages | 1 j | Une règle métier testable sans base, en un seul endroit. |
| 3 | **Publications après `SaveChangesAsync` (17)** : publier avant l'enregistrement, ou passer par un événement de domaine. Ajouter une règle d'architecture qui compte ces cas (liste d'écarts décroissante). | Voyages, Services, Messaging, Feed, Administration, Communities, Events | 1 j | Rend toutes les publications atomiques (ADR 0002). |
| 4 | **Événements de domaine sur les agrégats principaux** : `Booking` (acceptée, refusée, livrée, litige), `ServiceRequest` (acceptée, terminée), `Post` (supprimée → `ImagesReleased`). Les handlers n'appellent plus `NotifyAsync` / `PublishAsync`. | Voyages, Services, Feed | 2 à 3 j | Supprime la majorité des 41 publications manuelles. |
| 5 | **Avec le wallet** : `Money` stocké en type complexe EF, repository de l'agrégat `Wallet`, identifiants typés pour les nouveaux modules (ADR 0003). | Wallet | — | À faire au démarrage du module, pas avant. |

Une fois les étapes 1 à 3 faites, les trois principes seront respectés dans tous les modules. L'étape 4
améliore l'expressivité du domaine sans être bloquante. L'étape 5 accompagne le wallet.

## 5. Chiffres (état actuel)

| Indicateur | Valeur |
|---|---|
| Règles d'architecture vérifiées par `dotnet test` | 18 (7 sur les sources, 11 sur le code compilé), aucun écart toléré |
| Classes regroupant plusieurs handlers | 0 (36 découpées) |
| Entités enfants exposées par un port `IXxxDb` | 0 |
| Collections modifiables exposées par le domaine | 0 |
| Méthodes statiques avec accès base ou bus | 0 (règle `Static_methods_do_not_receive_database_or_bus`) |
| Handlers qui dépendent d'un autre handler | 0 (règle `Classes_do_not_depend_on_request_handlers`) |
| Classes de module avec plus de 7 dépendances | 0 (règle `Module_classes_have_at_most_seven_dependencies`) |
| Publications placées avant `SaveChangesAsync` (atomiques) | 23 ; 17 encore après |
| Agrégats qui lèvent des événements de domaine | 1 (`User`) |
