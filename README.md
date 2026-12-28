# BirdHelp

Application mobile Flutter pour signaler les animaux blessés, errants,
maltraités ou morts, et voir ceux signalés autour de soi.

## Fonctionnalités

- Connexion par email (avec vérification) ou Google, mot de passe oublié
- Signaler un animal : position sur la carte, catégorie, état, photo
- Carte des signalements dans un rayon de 1 à 200 km
- Consulter, modifier et supprimer ses signalements

## Lancer l'application

```bash
flutter run
```

L'application utilise le projet Supabase indiqué dans `lib/config.dart`. Le
schéma de la base est dans `supabase/` du dépôt
[API-birdhelp](https://github.com/PierreAlainPetrel/API-birdhelp).

## Réglages Supabase

- **Authentication > URL Configuration > Redirect URLs** : ajouter
  `birdhelp://auth`. Sans lui, les liens reçus par email n'ouvrent pas
  l'application.
- **Authentication > Sign In / Providers > Google** : activer, avec le client
  « Web » de `lib/config.dart`. Le projet Google Cloud doit aussi contenir un
  client « Android » avec le nom du paquet et l'empreinte SHA-1 de la clé de
  signature.

Sur iOS, Google demande un client « iOS » avec le bundle ID
`com.pierrealainpetrel.birdhelp`. Son identifiant va dans `lib/config.dart`,
inversé dans `ios/Runner/Info.plist`, et dans les « Client IDs » de Supabase,
après le client « Web », séparé par une virgule.

## Vérifier

```bash
flutter analyze
flutter test
```

## Organisation

- `lib/*_page.dart` : écrans ; `main_page.dart` contient la barre de navigation
- `lib/services/` : données, connexion, photos, position
- `lib/models/` : données échangées avec la base
