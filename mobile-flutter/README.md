# BéninConnect — application mobile Flutter

Reprise en Flutter de l'application utilisateur `mobile-expo/` (React Native).
L'application Expo reste en place et en production pendant la migration.

## Premier lancement

Les dossiers `ios/` et `android/` ne sont pas versionnés dans ce premier lot : on les génère une fois.

```bash
cd mobile-flutter
flutter create --org com.hbatech --project-name beninconnect --platforms ios,android .
flutter pub get
flutter run
```

`flutter create .` ajoute seulement les fichiers manquants : `lib/`, `test/`, `pubspec.yaml` ne sont pas modifiés.

Identifiant : `com.hbatech.beninconnect.rn` (iOS et Android), le même que l'app Expo, que la version Flutter remplace dans les stores. Les deux apps ne peuvent donc plus être installées côte à côte. Publication : `docs/PUBLICATION.md`.

## API

Par défaut : production (`https://api.monbenin.com`). En développement :

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:5080
```

Hors production, l'écran de connexion propose le compte de démonstration et le code de vérification fixe `123456`.

## Notifications push (Firebase)

Sans configuration, l'app fonctionne sans push (l'écran Notifications reste disponible).

1. Console Firebase (même projet que l'app Expo) : reprendre les apps Android et iOS `com.hbatech.beninconnect.rn`
   de l'app Expo ; iOS : importer la clé APNs (.p8) dans Cloud Messaging.
2. Copier `config/firebase.example.json` en `config/firebase.json` (non versionné) et y reporter les
   identifiants des deux apps (Paramètres du projet › Vos applications).
3. iOS : dans Xcode, cible Runner › Signing & Capabilities › + Capability › Push Notifications.
4. Lancer :
   ```bash
   flutter run --dart-define-from-file=config/firebase.json
   ```
5. Serveur : compte de service Firebase dans `Push__FcmCredentialsJson` (voir `docs/NOTIFICATIONS_PUSH.md`).

## Commandes

```bash
flutter analyze
flutter test
```

## Documentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) : organisation du code et règles.
- [docs/MIGRATION.md](docs/MIGRATION.md) : écrans portés et écrans restants.
