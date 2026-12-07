# BéninConnect — application mobile Flutter

Application des membres (iOS et Android). Elle remplace l'application React Native `mobile-expo/` et parle à l'API `server/`.

Flutter ≥ 3.47, Riverpod (état et injection), go_router (navigation), Dio (HTTP), Firebase Cloud Messaging (push).
Organisation du code : [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Lancer

```bash
cd mobile-flutter
flutter pub get
flutter run
```

Identifiant : `com.hbatech.beninconnect.rn` (iOS et Android), le même que l'app Expo qu'elle remplace dans les stores.
Publication : [docs/PUBLICATION.md](docs/PUBLICATION.md).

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
5. Serveur : compte de service Firebase dans `Push__FcmCredentialsJson` (voir `../docs/modules/NOTIFICATIONS_PUSH.md`).

## Commandes

```bash
flutter analyze
flutter test
```

## Documentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) : organisation du code et règles.
- [docs/MIGRATION.md](docs/MIGRATION.md) : écrans portés et écrans restants.
