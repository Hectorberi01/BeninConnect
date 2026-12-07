# ADR 0003 — Objets valeur et événements de domaine

Statut : **acceptée** · 03/12/2026 · Phase 4 de l'audit d'architecture (`Audits/audit-architecture-backend.md`, constats T9 et T10)

## Contexte

Les montants, poids, emails et téléphones étaient des `decimal` et des `string` validés à plusieurs endroits
(domaine, `Rules`, `ServiceRules`). Le futur wallet manipulera de l'argent : un montant sans devise y serait
l'erreur la plus coûteuse. Les événements d'intégration sont publiés à la main par les handlers, qui peuvent en oublier un.

## Décision

1. **Objets valeur dans `Shared/Domain`** (`readonly record struct`, immuables, égalité par valeur) :
   - `Money` : montant arrondi au centime + devise ISO à 3 lettres ; jamais d'opération entre deux devises ; jamais négatif.
   - `Weight` : kilos arrondis à 100 g, jamais négatif.
   - `EmailAddress` : forme valide, minuscules ; une seule règle pour le domaine et la validation des requêtes.
   - `PhoneNumber` : normalisation (séparateurs, caractères invisibles d'iOS) et contrôle de 8 à 15 chiffres.
2. **Pas de changement de colonnes pour l'instant.** Les agrégats gardent leurs colonnes (`PricePerKg`, `Currency`,
   `WeightKg`…), passent par les objets valeur pour valider et arrondir, et les exposent en propriétés calculées
   (`Trip.Price`, `Trip.Capacity`, `Trip.Reserved`, `Booking.Weight`, `ServiceOffering.Price`), ignorées par EF.
   Le wallet stockera `Money` directement (type complexe EF : montant + devise), avec sa propre migration.
3. **Événements de domaine.** Un agrégat implémente `IRaisesDomainEvents` et garde ses événements dans un champ
   privé `DomainEventList` (jamais une propriété, qu'EF mapperait). Au `SaveChangesAsync`, `OutboxInterceptor`
   les remet aux `IDomainEventHandler<T>` du module (couche Application) AVANT l'enregistrement : un handler qui
   publie un événement d'intégration l'écrit donc dans la même transaction (ADR 0002). Un handler en échec fait
   échouer l'enregistrement.
4. **Migration progressive.** Pilote : `User.VerifyEmail` lève `EmailVerified`, traduit en `MemberVerified` par
   `PublishMemberVerified` ; le handler HTTP ne publie plus rien. Étendu le 03/12 (DDD étape 4) à `Booking`, `Trip`, `TripReview`
   (Voyages), `ServiceRequest`, `Review`, `ProviderProfile` (Services), `Post`, `Comment` (Feed) : un handler par fait
   (`VoyagesNotifications`, `ServicesNotifications`, `FeedDomainEvents`).
   - Un fait porte l'entité concernée (traitement dans le même processus, jamais sérialisé) ; le handler lit son état au moment
     de l'enregistrement (ex. `ServiceRequested` voit la conversation rattachée juste avant).
   - Une entité enfant (`Booking`, `Comment`) lève elle-même ses faits ; ses changements d'état passent par la racine quand ils
     touchent l'agrégat (`Trip.CancelBooking`, `Trip.CancelBookingOfDeletedSender`).
   - Les notifications qui croisent plusieurs agrégats (alertes de trajet, décision sur un justificatif) restent dans Application.
   - Le jeu de démonstration retire les faits de ses contenus générés (`PullDomainEvents`) : aucune notification au chargement.
5. **Repositories : pas maintenant.** Les ports `IXxxDb` n'exposent plus que des racines (ADR 0001, T3) et les classes
   `*Support` centralisent déjà le chargement (`BookingSupport.LoadAsync`). Un repository sera créé avec le wallet,
   où le verrouillage et les invariants l'imposent.
6. **Identifiants fortement typés** : seulement pour les nouveaux modules (Wallet, Billetterie), pas de migration des modules existants.

## Conséquences

- Les règles sur l'argent et les poids sont au même endroit et testées (`ValueObjectTests`).
- Aucune migration ; le modèle EF ne change pas.
- Un agrégat qui lève un événement n'a plus besoin que son handler pense à le publier.

## Vérification

- `ValueObjectTests`, `UserDomainTests.The_right_code_verifies_the_email_once` (événement levé puis retiré).
- `EmailVerificationTests.Verifying_the_email_sends_the_welcome_notification` (chaîne complète jusqu'à la notification).
