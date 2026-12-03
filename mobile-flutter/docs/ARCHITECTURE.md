# Architecture

Clean Architecture découpée par fonctionnalité. Riverpod 3 (état et injection), GoRouter (navigation), Dio (HTTP).

## Arborescence

```
lib/
├── main.dart                     Point d'entrée
├── app/
│   ├── app.dart                  MaterialApp (thèmes, routeur, langue)
│   ├── bootstrap.dart            Initialisations avant le premier écran
│   └── router/                   Routes, redirections selon la session
├── core/                         Technique, sans écran
│   ├── config/                   URL de l'API, constantes
│   ├── errors/                   AppException (message lisible)
│   ├── network/                  Dio, intercepteur JWT, conversion des erreurs
│   ├── storage/                  Trousseau (jeton) et SharedPreferences
│   ├── theme/                    Couleurs, typographie, ombres, ThemeData
│   ├── ui/                       Toast global, dimensions communes
│   └── utils/                    Validation, dates, images
├── shared/
│   ├── widgets/                  TOUS les widgets partagés, un widget par fichier
│   └── models/                   Petits types partagés par plusieurs pages
└── features/
    └── <fonctionnalité>/
        ├── domain/               Dart pur : entités, contrats de dépôt, cas d'usage
        ├── data/                 Modèles JSON, sources de données, dépôts
        ├── di/                   Providers Riverpod (câblage)
        └── presentation/
            ├── controllers/      État partagé par la fonctionnalité (ex. session)
            └── pages/<page>/
                ├── <page>_page.dart   Assemble les widgets, aucune logique métier
                ├── logic/             Controller (Notifier), état, validation
                └── widgets/           Widgets propres à cette page
```

## Règles

1. **Une responsabilité par fichier** : une page, un widget, un controller, un état, un cas d'usage.
2. **La page assemble** : elle lit l'état, passe les callbacks, gère les `TextEditingController` et la navigation. Elle ne définit pas de widget et ne contient pas de règle métier.
3. **La logique va dans `logic/`** : le controller valide, appelle les cas d'usage et met à jour l'état. Il ne connaît ni `BuildContext` ni la navigation.
4. **Widgets** : propres à une page dans `pages/<page>/widgets/`. Dès qu'un widget sert à deux pages, il passe dans `lib/shared/widgets/`.
5. **Dépendances** : `presentation → domain ← data`. `domain` n'importe ni Flutter, ni Dio, ni Riverpod.
6. **Injection** : les providers sont déclarés dans `di/` ; les tests remplacent les dépôts via `ProviderContainer(overrides: …)`.
7. **Navigation après connexion** : aucun écran ne navigue vers l'accueil. Le routeur suit `sessionControllerProvider` et redirige (`app/router/app_redirect.dart`).
8. **Imports** : toujours `package:beninconnect/...`.

## Flux d'une action (connexion)

```
LoginPage ──submit()──▶ LoginController ──▶ Login (cas d'usage) ──▶ AuthRepository
                                │                                        │
                                └──▶ SessionController.start() ◀─────────┘
                                              │
                         GoRouter (refreshListenable) ──▶ /home
```

## Ajouter un écran

1. Entités et contrat de dépôt dans `domain/`, cas d'usage dans `domain/usecases/`.
2. Modèle JSON, source distante et implémentation dans `data/`.
3. Providers dans `di/<feature>_providers.dart`.
4. `presentation/pages/<page>/` avec `logic/` et `widgets/`.
5. Route dans `app/router/app_routes.dart` et `app_router.dart`.
6. Tests : validateur, entité, dépôt (mocktail) et redirection si besoin.
