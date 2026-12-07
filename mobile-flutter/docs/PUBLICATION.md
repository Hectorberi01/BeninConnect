# Publication de l'app Flutter

La version Flutter remplace l'app Expo dans les stores : même identifiant `com.hbatech.beninconnect.rn`, même fiche App Store (id6832112483) et Play Store. Version de départ : `1.2.0` (l'app Expo est en `1.1.4`).

## À faire une fois

1. **Numéros de build** : le numéro passé au build doit dépasser le dernier envoyé, builds Expo compris (Play Console > Versions, App Store Connect > TestFlight ; ou `eas build:version:get`).
2. **Clé d'envoi Android** : reprendre la clé d'envoi de l'app Expo (`eas credentials` > Android > Download keystore). Elle va dans les secrets du workflow (voir plus bas) ou, en local, dans `android/key.properties` (jamais commité) :
   ```
   storeFile=upload.jks
   storePassword=…
   keyAlias=…
   keyPassword=…
   ```
3. **Firebase** : reprendre les apps `com.hbatech.beninconnect.rn` du projet Firebase de l'app Expo et remplir `config/firebase.json` (modèle : `config/firebase.example.json`). La clé APNs est déjà importée.
4. **iOS** : ouvrir `ios/Runner.xcworkspace`, équipe `QSVS3QW2NQ`. `Runner.entitlements` déclare les push et le domaine `applinks:monbenin.com` : vérifier que le profil de provisionnement les inclut (Signing & Capabilities).
5. **Liens universels** (serveur) : renseigner `AppLinks__AppleTeamId=QSVS3QW2NQ` et `AppLinks__AndroidCertSha256` (Play Console > Intégrité de l'application > empreinte SHA-256 de la clé de signature). Sans ces valeurs, `/.well-known/…` répond 404 et les liens s'ouvrent dans le navigateur.
6. **Compte de revue** (serveur) : `Review__Emails` et `Review__ApiUrl` en production. L'app suit la réponse 421 vers l'API de revue, comme l'app Expo, et y reste jusqu'à la déconnexion.

## Construire

- **CI** : Actions > *Mobile Flutter release* > Run workflow, avec le numéro de build. Produit l'AAB signé (option : envoi en brouillon sur la piste interne) et vérifie la compilation iOS.
  Secrets : `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `GOOGLE_PLAY_SERVICE_ACCOUNT`, `FIREBASE_CONFIG_JSON`.
- **iOS (local)** :
  ```
  flutter build ipa --release --build-number=<N> --dart-define-from-file=config/firebase.json
  ```
  puis envoi avec Transporter ou Xcode > Organizer.
- **Android (local)** :
  ```
  flutter build appbundle --release --build-number=<N> --dart-define-from-file=config/firebase.json
  ```

## Après la mise en ligne

- Console d'administration > Versions : déclarer `1.2.0` comme dernière version. Les apps Expo restantes verront le bandeau « mise à jour disponible » ; passer la version minimale à `1.2.0` les bloque sur l'écran « Mettez à jour ».
- Les mises à jour à chaud EAS (workflow *Mobile update*) ne concernent plus que les apps Expo : ne plus les publier une fois la migration terminée.

## Changements visibles pour les membres

- **Une reconnexion** à la première ouverture : le jeton de l'app Expo n'est pas relu (stockage chiffré propre à Expo).
- Les notifications reprennent après la connexion (jeton FCM enregistré à ce moment).
- Le contenu (publications, messages, profils) est inchangé : il vient du serveur.

## Recette avant envoi

- Connexion, inscription avec code, mot de passe oublié ; compte de revue (email listé dans `Review__Emails`).
- Lien `https://monbenin.com/post/<id>` : app fermée, ouverte, et sans session (le lien s'ouvre après la connexion).
- Notification push reçue app fermée, ouverture de l'écran concerné.
- Écran « Mettez à jour » : version minimale temporairement au-dessus de `1.2.0` sur l'API de test.
- Message vocal, photo, PDF dans une discussion ; vidéo dans une publication.
- Recadrage : photo de profil (carré) et couverture (16:9), sur Android et iPhone.
- Chiffre de l'icône : push reçu app fermée, puis remis à jour après lecture et retiré à la déconnexion.
- Vidéo d'une publication : elle s'arrête quand on la fait défiler hors écran ou qu'on ouvre une autre page.
