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

Identifiant généré : `com.hbatech.beninconnect`. Il diffère de l'app Expo (`com.hbatech.beninconnect.rn`), ce qui permet d'installer les deux apps côte à côte pendant la migration. Pour remplacer l'app Expo dans les stores, il faudra reprendre `com.hbatech.beninconnect.rn`.

## API

Par défaut : production (`https://api.monbenin.com`). En développement :

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:5080
```

Hors production, l'écran de connexion propose le compte de démonstration et le code de vérification fixe `123456`.

## Commandes

```bash
flutter analyze
flutter test
```

## Documentation

- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) : organisation du code et règles.
- [docs/MIGRATION.md](docs/MIGRATION.md) : écrans portés et écrans restants.
