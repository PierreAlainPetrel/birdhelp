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
  defaultValue: '335305026788-2jf7ppu28vp9759d5cn00lqtqvu2tk3j.apps.googleusercontent.com',
);

/// Identifiant client Google de type « iOS ». Il doit aussi figurer, inversé,
/// dans les URL de `ios/Runner/Info.plist` et dans les Client IDs de Supabase.
const googleIosClientId = String.fromEnvironment(
  'GOOGLE_IOS_CLIENT_ID',
  defaultValue: '335305026788-bntj2bkqknd19cpen4e0rq1fg3uqrjuo.apps.googleusercontent.com',
);

/// Adresse ouverte par les liens reçus par email. Elle doit figurer dans les
/// « Redirect URLs » de Supabase.
const authRedirectUrl = 'birdhelp://auth';
