# BirdHelp

Application mobile Flutter pour signaler les animaux blessés, errants,
maltraités ou morts, et voir ceux signalés autour de soi.

## Fonctionnalités

- Connexion par email (avec vérification) ou Google, mot de passe oublié
- Signaler un animal : position sur la carte, catégorie, état, photo
- Carte des signalements dans un rayon de 1 à 200 km
- Consulter, modifier et supprimer ses signalements

## Lancer l'application

L'application a besoin de l'[API](https://github.com/PierreAlainPetrel/API-birdhelp).
Depuis l'émulateur Android, avec l'API sur le port 8000 de l'ordinateur :

```bash
flutter run
```

Avec une autre adresse :

```bash
flutter run --dart-define=API_URL=https://mon-api.example
```

iOS n'est pas configuré : il manque `ios/Runner/GoogleService-Info.plist`.

## Vérifier

```bash
flutter analyze
flutter test
```

## Organisation

- `lib/*_page.dart` : écrans ; `main_page.dart` contient la barre de navigation
- `lib/services/` : API, connexion, photos (Firebase Storage), position
- `lib/models/` : données échangées avec l'API
