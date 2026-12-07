# Migration depuis mobile-expo

Référence : `mobile-expo/src/app/` (Expo Router). Statuts : **Porté**, **Partiel**, **À porter**.

## Écrans

| Écran Expo | Dossier Flutter cible | Statut |
|---|---|---|
| `index.tsx` (démarrage) | `features/splash/.../splash` | Porté |
| `onboarding.tsx` | `features/onboarding/.../onboarding` | Porté |
| `(auth)/login.tsx` | `features/auth/.../login` | Porté |
| `(auth)/register.tsx` | `features/auth/.../register` | Porté (pays et ville avec suggestions) |
| `(auth)/verify-email.tsx` | `features/auth/.../verify_email` | Porté |
| `(auth)/forgot-password.tsx` | `features/auth/.../forgot_password` | Porté |
| `(tabs)/_layout.tsx` + `GlassTabBar` | `features/shell/.../main_shell` | Porté (menu radial « + » : Publication, Événement, Voyage si le module est ouvert, Service, Communauté) |
| `(tabs)/home.tsx` | `features/feed/.../home` | Porté : bannières du tableau de bord seulement, raccourcis colorés, événements à venir, fil (offres d'emploi en commentaire) |
| `(tabs)/profile.tsx`, `ProfileView` | `features/profile/.../profile` | Porté : couverture, avatar (changement direct), statistiques, à propos, communautés, grille / fil / enregistrés, options signaler / bloquer (bloc Voyages : lot 11) |
| `(tabs)/communities.tsx` | `features/communities/.../communities` | Porté : recherche, catégories, adhésion, création |
| `(tabs)/messages.tsx` | `features/messages/.../messages` | Porté : équipe épinglée, recherche, suppression par appui long, badge de non lus |
| `(tabs)/publish.tsx`, `CreateMenu`, `post/new.tsx` | `features/posts/.../post_editor`, `features/shell/.../create_menu_sheet` | Porté : texte, @mentions, photos (10), vidéo (60 s, compressée en 720p), communauté, visibilité, modification (`/post/:id/edit`) |
| `post/[id].tsx` + `CommentsPanel` | `features/posts/.../post_detail` | Porté : commentaires, réponses, réactions, épingle, @mentions (les commentaires s'ouvrent dans la page, pas dans une feuille) |
| `tag/[tag].tsx` | `features/posts/.../hashtag` | Porté (grille et fil) |
| `post/send.tsx` | `features/messages/.../post_send` | Porté |
| `community/[id]/index.tsx` | `features/communities/.../community_detail` | Porté : infos, adhésion, partage, signalement, publications, membres, événements, couverture (créateur et modérateurs) |
| `community/[id]/members.tsx` | `features/communities/.../community_members` | Porté |
| `community/new.tsx` | `features/communities/.../community_create` | Porté (couvertures prédéfinies ou photo importée) |
| `conversation/[id]`, `conversation/new` | `features/messages/.../conversation`, `new_conversation` | Porté : réponses, modification (15 min), suppression, réactions, photo, PDF, message vocal, saisie en cours, présence, blocage |
| `events/index`, `[id]`, `new` | `features/events/.../events`, `event_detail`, `event_create` | Porté (date et heure choisies avec les sélecteurs du système) |
| `jobs/index`, `[id]`, `favorites` | `features/jobs/.../jobs`, `job_detail`, `job_favorites` | Porté : recherche, pays, contrat, télétravail, pagination, favoris, signalement, postuler sur la source |
| `services/*` (10 écrans) | `features/services/.../services`, `service_search`, `provider_detail`, `service_favorites`, `provider_space`, `provider_profile`, `offering_form`, `service_requests`, `service_quote`, `service_review` | Porté (date souhaitée choisie avec le sélecteur du système) |
| `voyages/*` (8 écrans) | `features/voyages/.../voyages`, `trip_detail`, `trip_publish`, `voyages_mine`, `trip_book`, `booking_deliver`, `voyage_review`, `route_alerts` | Porté (dates choisies avec le sélecteur du système ; « Proposer mes kilos » ouvre une page et non une fenêtre) |
| `notifications.tsx` | `features/notifications/.../notifications` | Porté : catégories, tout lire, tout effacer, suppression, ouverture de la cible (événements : lot 8) |
| `search.tsx` | `features/search/.../search` | Porté : membres, publications (« #tag » compris), communautés (avec adhésion), événements ; portées et suggestions |
| `user/[id].tsx`, `user/qr.tsx` | `features/profile/.../profile` (même page), `profile_qr` | Porté |
| `profile/edit.tsx` | `features/profile/.../profile_edit` | Porté |
| `settings.tsx` | `features/settings/.../settings` | Porté : thème, confidentialité, notifications (réglage local), à propos, contacter l'équipe ; outils développeur non repris |
| `account/blocked.tsx`, `account/delete.tsx` | `features/account/.../blocked_users`, `delete_account` | Porté |

## Publications (lot 3, porté)

J'aime, enregistrement, partage hors de l'app (compté), menu (épingler, supprimer, signaler, bloquer), texte enrichi (@mentions, #hashtags, liens), carrousel, cœur au double appui, visionneuse plein écran, lecteur vidéo. Les écrans ouverts sont synchronisés par `PostEventBus`.

## Création (lot 4, porté)

Éditeur commun création / modification, envoi des médias avec progression (`api/media`, `api/media/video`), confirmation avant d'abandonner un brouillon, création de communauté, menu « + ».

Non repris : images de démonstration du sélecteur Expo (jeu de photos intégrées). Les permissions iOS (photos, caméra, micro) sont dans `Info.plist`.

## Profils et compte (lot 5, porté)

Les noms, avatars, @mentions et membres des communautés ouvrent `/user/:id`. Les raccourcis « Mes activités » ouvrent l'espace prestataire, les demandes, les prestataires favoris et les offres favorites.

## Messagerie (lot 6, porté)

Temps réel : client SignalR maison (protocole JSON sur WebSocket, `features/messages/data/datasources/realtime/`), reconnexion 0 / 2 / 5 / 10 / 30 s, reconnexion au retour au premier plan et rechargement des messages manqués. Événements : `messageCreated`, `messageUpdated`, `conversationRead`, `typing` ; envoi `Typing` toutes les 3 s au plus.

Plugins natifs ajoutés : `record` (vocal), `just_audio` + `audio_session` (lecture), `file_picker` (PDF), `path_provider`. Permissions Android ajoutées : INTERNET, RECORD_AUDIO, CAMERA.

Non repris : réponse simulée de la démo.

## Notifications (lot 7, porté)

Écran Notifications, compteur de la cloche (relu au retour au premier plan et à chaque push reçue). Push Firebase (`firebase_messaging`, bannière locale app ouverte avec `flutter_local_notifications`, sauf pour la discussion affichée), inscription du téléphone avec les catégories coupées, désinscription AVANT d'effacer la session (`SignOutHooks`), ouverture de l'écran au toucher (y compris au lancement).

Serveur : jetons FCM acceptés (`PushDevice.IsFcmToken`), envoi FCM HTTP v1 (`FcmPushSender`, jeton OAuth signé avec le compte de service), aiguillage Expo / FCM (`RoutingPushSender`). Configuration : `Push__FcmCredentialsJson`.

Sans `config/firebase.json`, l'app fonctionne sans push.

## Événements (lot 8, porté)

Liste (recherche différée, catégories, ville, période), détail (horaire, adresse, places, organisateur, communauté, partage), inscription / désinscription synchronisée sur tous les écrans (`EventUpdatesController`), création (communauté proposée depuis sa page), onglet Événements des communautés, prochains événements sur l'accueil, ouverture depuis une notification.

## Emplois (lot 9, porté)

Liste paginée par curseur (20 offres, sans doublon), recherche différée (350 ms), filtres Pays et Contrat avec le nombre d'offres (`api/jobs/filters`), Télétravail. Favoris synchronisés sur tous les écrans (`JobFavoritesController`, annulés si l'API refuse). Détail : informations, description, rappel de la source, signalement (4 motifs), « Postuler sur … » ouvre le site de la source (désactivé si l'offre a expiré). Accès : accueil (« Offres d'emploi »), profil › Mes activités.

Partagé : `JobCard`, `JobTile`, `CompanyLogo`, `JobFavoriteButton`, `InfoLine` (sorti des événements).

## Services (lot 10, porté)

Accueil Services (recherche, ville « Près de », catégories, prestataires proches), recherche paginée (catégorie, ville et rayon, à domicile, pros vérifiés, 4★, prix maximum, tri), fiche prestataire (offres et photos, avis vérifiés paginés, réponse du prestataire, appel, devis, signalements), favoris synchronisés (`ProviderFavoritesController`), espace prestataire (statut, envoi en vérification, offres, justificatifs photo ou PDF), assistant du profil en 3 étapes, formulaire d'offre (8 photos, 3 envois à la fois), demandes envoyées et reçues (accepter, refuser avec motif, terminer, annuler, avis), demande de devis (ouvre la discussion), avis.

Transverse : villes et pays de `data/cities.ts` portés dans `features/places` ; champs `CityField` et `CountryField` avec suggestions (partagés). Partagé aussi : `ProviderCardView`, `ProviderFavoriteButton`, `StarRating`, `RatingSummary`, `VerificationTag`, `NoticeBox`, `ToggleChip`, `SwitchRow` (sorti des paramètres).

Icônes des catégories : noms Material Community du serveur convertis en icônes Material (`CategoryIcons`) ; une icône inconnue affiche une poignée de main.

## Voyages (lot 11, porté)

Écrans visibles seulement si `api/trips/status` ouvre le module (`VoyagesGate`). Recherche de départs paginée (ville et pays de départ et d'arrivée, date limite, type de colis) et création d'alerte depuis une recherche vide ; détail du trajet (conditions, voyageur, ma réservation, objets interdits, liens douane, avis des expéditeurs, signalement) ; publication et modification en 2 étapes ; mes voyages (réservations reçues : accepter, refuser avec motif, confirmer la livraison par code) et mes envois (code de remise affiché une fois et partageable, nouveau code, annulation, litige, avis) ; alertes de trajet (5 au plus). Profil : bloc Voyages (livraisons, note, badge, trajets à venir) et raccourci « Mes voyages et envois ».

Partagé : `TripCardView`, `TripTile`, `TripRoute`, `VoyagePersonAvatar`, `BookingStatusTag`, `ParcelCategoryChips`, `ProhibitedNotice`, `TrustedTag`, `PlaceFields`, `DayPickerField` (aussi utilisé par la demande de devis), `StepProgress` et `StarPicker` (sortis des services).

## Accueil et recherche (lot 12, porté)

Bannières de la console (`api/banners`, feature `banners`) : image 16:9, lien facultatif et jusqu'à 4 boutons ; cible d'écran inconnue ou Voyages fermé : bouton masqué ; lien https ouvert dans le navigateur intégré. Seules les bannières actives du tableau de bord s'affichent (le serveur filtre les masquées et hors dates) ; aucune bannière en ligne : pas de bannière. Les diapositives par défaut et l'encart « Tu voyages ? » codés en dur ont été retirés. Raccourcis colorés Services (vert), Voyages (bleu), Emplois (orange), Événements (violet). Section « offres d'emploi » de l'accueil mise en commentaire dans `home_page.dart` (les offres restent accessibles par le raccourci Emplois). L'encart Services provisoire du lot 10 est retiré.

Recherche globale : texte différé de 300 ms, portées (Tout, Membres, Publications, Communautés, Événements), suggestions. Les communautés sont filtrées sur la liste déjà chargée (adhésion possible depuis les résultats) ; publications cherchées par `api/posts?search=`.

## Avant publication (lot 13, porté)

- **Compte de revue Apple / Google** : réponse 421 suivie vers l'API de revue (`ApiEndpoint`, `ReviewRedirectException`), pour la connexion, l'inscription, le code et le mot de passe oublié ; mémorisée avec la session, oubliée à la déconnexion ; médias et temps réel suivent la même API.
- **Contrôle de version** (`features/app_updates`) : `api/app/installations` au démarrage, après connexion et au retour (6 h au plus), repli sur `api/app/version` ; écran bloquant si obligatoire, bandeau fermable si conseillée.
- **Liens universels** `monbenin.com/post|user|events|community/…` (intent-filter Android, `Runner.entitlements` iOS) ; un lien reçu sans session est ouvert après la connexion.
- **Identifiant** `com.hbatech.beninconnect.rn`, nom affiché « BéninConnect », version `1.2.0`, signature Android par `android/key.properties`.
- **CI/CD** : job Flutter dans `ci.yml` (analyse, tests) ; workflow manuel `mobile-flutter-release.yml`. Étapes de publication : `docs/PUBLICATION.md`.

## Finitions (lot 14, porté)

- **Hashtags** : grille 3 colonnes par défaut, bascule vers le fil.
- **Vidéos** : pause quand moins de la moitié est visible, sous une autre page ou un autre onglet, et en arrière-plan.
- **Recadrage** (`image_cropper`) : photo de profil carrée, couvertures en 16:9 (profil, communauté), photo prestataire carrée. `UCropActivity` déclarée dans le manifeste Android. Si le recadrage est indisponible, la photo part entière.
- **Pays / ville avec suggestions** : inscription, création d'événement et de communauté, modification du profil (`CountryCityFields`). Pays libre (liste non exhaustive) ; une ville choisie remplit le pays vide.
- **Notifications** : liste rechargée à chaque push reçu et au retour dans l'app (le serveur n'envoie pas d'événement temps réel pour les notifications).
- **Chiffre de l'icône** (`app_badge_plus`) : non lues, corrigé après lecture et au retour ; 0 à la déconnexion. Android : seulement sur les lanceurs qui l'acceptent.

Thème sombre : réglable dans Paramètres › Apparence.

## Non repris

- Source de données « démo hors ligne » (mock) : la version Flutter utilise toujours l'API.
- Mises à jour OTA (EAS Update) : pas d'équivalent natif ; Shorebird si besoin.
