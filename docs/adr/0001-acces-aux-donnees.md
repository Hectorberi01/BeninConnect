# ADR 0001 — Accès aux données dans les modules

Statut : **acceptée** · 03/12/2026 · Suite de l'audit d'architecture (`Audits/audit-architecture-backend.md`, constats T3, T5, T6, T7)

## Contexte

Chaque module expose à sa couche Application un port `IXxxDb` qui donne des `DbSet<T>` EF Core
(modèle « Clean Architecture » de Jason Taylor). C'est efficace pour les lectures (projections LINQ),
mais rien n'empêchait :

- de modifier une entité enfant sans passer par sa racine d'agrégat (`IVoyagesDb.Bookings` à côté de `Trip.Bookings`) ;
- de lire ou d'écrire la base depuis un endpoint, en dupliquant les règles (pages de partage, `/api/admin/system`) ;
- de perdre une mise à jour quand deux requêtes modifient la même entité (seul Voyages a un jeton de concurrence).

Réécrire tous les modules avec des repositories coûterait cher pour un gain faible sur les lectures.

## Décision

1. **Lectures (requêtes)** : `IXxxDb` reste autorisé dans les handlers de requêtes, en `AsNoTracking()` avec projection vers un DTO.
2. **Écritures (commandes)** : on charge la **racine d'agrégat** (avec les enfants nécessaires), on appelle une méthode du
   domaine, puis `SaveChangesAsync`. Jamais d'`Add` / `Remove` direct sur une entité enfant.
3. **Un port `IXxxDb` n'expose en `DbSet` que des racines.** Une entité enfant dont on a besoin pour une recherche
   s'expose en `IQueryable<T>` sans suivi :
   ```csharp
   IQueryable<Booking> BookingsQuery { get; } // DbContext : Set<Booking>().AsNoTracking()
   ```
4. **Collections du domaine en lecture seule** : champ privé + `IReadOnlyList<T>` / `IReadOnlyCollection<T>`,
   EF configuré en accès par champ (`UsePropertyAccessMode(PropertyAccessMode.Field)`).
5. **Opérations en masse** (`ExecuteUpdateAsync` / `ExecuteDeleteAsync`) seulement là où aucun invariant n'est en jeu :
   purges (suppression de compte, rétention), compteurs incrémentés de façon atomique.
6. **Concurrence** : verrou optimiste sur la colonne système `xmin` (`e.HasRowVersion()` dans le DbContext, aucune colonne
   ajoutée) pour les racines modifiées par plusieurs acteurs : User, AdminUser, HomeBanner, Report, Community, CommunityEvent,
   ContentCandidate, EditorialSource, JobOffer, JobSourceConfig, JobSettings, ProviderProfile, ServiceOffering, ServiceRequest,
   Review, ServicesSettings, AppRelease, VoyagesSettings (Trip et UpdateCampaign l'avaient déjà).
   `DbUpdateConcurrencyException` → HTTP 409 « rechargez et réessayez ».
   - Un invariant porté par une collection enfant (capacité d'un événement) doit modifier la ligne de la racine
     (`CommunityEvent.Revision`, `Trip.UpdatedAt`), sinon le verrou ne joue pas.
   - Pas de verrou sur Post, Comment, Conversation, Notification : écritures très concurrentes sans invariant.
     Les compteurs de Post (`CommentCount`, `ShareCount`) sont ignorés par `SaveChanges` et modifiés par
     `IFeedDb.AdjustCountersAsync` (UPDATE atomique).
   - Une entité versionnée ne se modifie jamais après un chargement `AsNoTracking` (le jeton serait absent).
7. **Api** : un endpoint ne reçoit ni DbContext ni `IXxxDb` ; il envoie une commande ou une requête (`ISender`).
8. **Implémentation d'un contrat (`IXxxModule`)** : une lecture peut rester dans Infrastructure ; une action qui porte
   une règle métier ou publie un événement délègue à la couche Application (facade qui envoie la commande).
9. **Repositories** : pas de généralisation. On en introduit un pour un agrégat sensible quand il faut le tester
   sans base (Trip, ProviderProfile, Conversation, futur Wallet).

## Conséquences

- Les invariants d'un agrégat ne peuvent plus être contournés par la couche Application.
- Les handlers de commandes restent testables via l'API (Testcontainers) ; les règles se testent dans le domaine.
- Les écarts actuels sont listés dans les tests et doivent disparaître au fil des phases 2 et 3 du plan.

## Vérification

`ArchitectureTests` (fichier `ArchitectureTests.Compiled.cs`) :
`Api_does_not_access_the_database`, `Database_ports_only_expose_aggregate_roots`,
`Domain_entities_do_not_expose_mutable_collections`, `Contract_implementations_in_infrastructure_do_not_orchestrate_use_cases`.
Chaque règle a sa liste d'écarts connus : un nouvel écart fait échouer le test, un écart corrigé aussi tant qu'il reste listé.
