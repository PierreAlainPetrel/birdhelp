/// Adresse de l'API, à fournir au lancement :
/// `flutter run --dart-define=API_URL=https://mon-api.example`
///
/// Par défaut : l'API lancée sur l'ordinateur, vue depuis l'émulateur Android.
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8000',
);
