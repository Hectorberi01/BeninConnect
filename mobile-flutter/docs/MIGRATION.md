# Migration depuis mobile-expo

Référence : `mobile-expo/src/app/` (Expo Router). Statuts : **Porté**, **Partiel**, **À porter**.

## Écrans

| Écran Expo | Dossier Flutter cible | Statut |
|---|---|---|
| `index.tsx` (démarrage) | `features/splash/.../splash` | Porté |
| `onboarding.tsx` | `features/onboarding/.../onboarding` | Porté |
| `(auth)/login.tsx` | `features/auth/.../login` | Porté |
| `(auth)/register.tsx` | `features/auth/.../register` | Porté (pays et ville en texte libre) |
| `(auth)/verify-email.tsx` | `features/auth/.../verify_email` | Porté |
| `(auth)/forgot-password.tsx` | `features/auth/.../forgot_password` | Porté |
| `(tabs)/_layout.tsx` + `GlassTabBar` | `features/shell/.../main_shell` | Porté (menu « + » à porter) |
| `(tabs)/home.tsx` | `features/feed/.../home` | Partiel : fil, pagination, j'aime, lien vers la communauté |
| `(tabs)/profile.tsx`, `ProfileView` | `features/profile/.../profile` | Partiel : identité, déconnexion |
| `(tabs)/communities.tsx` | `features/communities/.../communities` | Porté : recherche, catégories, adhésion (création « + » à porter) |
| `(tabs)/messages.tsx` | `features/messages/.../messages` | À porter |
| `(tabs)/publish.tsx`, `CreateMenu`, `post/new.tsx` | `features/posts/.../post_editor` | À porter |
| `post/[id].tsx`, `post/send.tsx`, `tag/[tag].tsx` | `features/posts/.../post_detail`, `post_send`, `hashtag` | À porter |
| `community/[id]/index.tsx` | `features/communities/.../community_detail` | Partiel : infos, adhésion, publications, membres (manque : onglet Événements, couverture, partage, signalement) |
| `community/[id]/members.tsx` | `features/communities/.../community_members` | Porté |
| `community/new.tsx` | `features/communities/.../community_create` | À porter |
| `conversation/[id]`, `conversation/new` | `features/messages/.../conversation`, `new_conversation` | À porter |
| `events/index`, `[id]`, `new` | `features/events/...` | À porter |
| `jobs/index`, `[id]`, `favorites` | `features/jobs/...` | À porter |
| `services/*` (10 écrans) | `features/services/...` | À porter |
| `voyages/*` (8 écrans) | `features/voyages/...` | À porter |
| `notifications.tsx` | `features/notifications/...` | À porter |
| `search.tsx` | `features/search/...` | À porter |
| `user/[id].tsx`, `user/qr.tsx` | `features/users/.../user_profile`, `user_qr` | À porter |
| `profile/edit.tsx` | `features/profile/.../profile_edit` | À porter |
| `settings.tsx` | `features/settings/...` | À porter |
| `account/blocked.tsx`, `account/delete.tsx` | `features/account/...` | À porter |

## Accueil : éléments restants

Bannières (`HomeHero`, API `getHomeBanners`), raccourcis d'exploration, encart Voyages, événements à venir, compteur de notifications, commentaires (feuille), partage, envoi, enregistrement, menu de la publication, mentions et hashtags cliquables (`RichText`), lecteur vidéo.

## Transverse à porter

- **Compte de revue Apple / Google** : redirection HTTP 421 vers l'API de revue (`authRequest` dans `data/index.ts`). À faire AVANT de publier l'app Flutter.
- Notifications push (FCM + APNs) et badge de l'icône.
- Temps réel SignalR (messages, notifications).
- Contrôle de version installée (`reportInstallation`, mise à jour obligatoire).
- Visionneuse d'images, recadrage, envoi de photos et vidéos.
- Champs pays / ville avec suggestions (`data/cities.ts`).
- Liens universels `monbenin.com/post/…`.
- Thème sombre : prêt dans `AppColors.dark` ; il manque le réglage.

## Non repris

- Source de données « démo hors ligne » (mock) : la version Flutter utilise toujours l'API.
- Mises à jour OTA (EAS Update) : pas d'équivalent natif ; Shorebird si besoin.
