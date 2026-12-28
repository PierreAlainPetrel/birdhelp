/// Projet Supabase utilisé. Ces deux valeurs sont publiques par nature : ce
/// sont les règles d'accès de la base qui protègent les données.
///
/// Pour viser un autre projet :
/// `flutter run --dart-define=SUPABASE_URL=… --dart-define=SUPABASE_KEY=…`
const supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://awpzhoouutmzxvbfonlr.supabase.co',
);
const supabaseKey = String.fromEnvironment(
  'SUPABASE_KEY',
  defaultValue: 'sb_publishable_qiG5BJiSkG9C-qsNhCztXw_rs5tJhuG',
);

/// Identifiant client Google de type « Web », le même que dans Supabase.
const googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '335305026788-nj7ugvemlskn0b6rlgqvjo2khroavr6c.apps.googleusercontent.com',
);

/// Adresse ouverte par les liens reçus par email. Elle doit figurer dans les
/// « Redirect URLs » de Supabase.
const authRedirectUrl = 'birdhelp://auth';
