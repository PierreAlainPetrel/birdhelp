import 'dart:async';

import 'package:birdhelp/config.dart';
import 'package:birdhelp/home_page.dart';
import 'package:birdhelp/main_page.dart';
import 'package:birdhelp/new_password_page.dart';
import 'package:birdhelp/services/auth_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(const MyApp());
}

final navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "BirdHelp",
      scaffoldMessengerKey: Utils.messengerKey,
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green),
      home: const RootPage(),
    );
  }
}

/// Affiche l'accueil public ou l'application selon l'état de connexion, et
/// réagit aux liens reçus par email.
class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  late final StreamSubscription<AuthState> _subscription;
  Session? _session = AuthService.session;

  @override
  void initState() {
    super.initState();
    _subscription = AuthService.changes.listen(_onChange, onError: _onError);
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  void _onChange(AuthState state) {
    setState(() => _session = state.session);
    final navigator = navigatorKey.currentState;
    switch (state.event) {
      case AuthChangeEvent.signedIn || AuthChangeEvent.signedOut:
        navigator?.popUntil((route) => route.isFirst);
      case AuthChangeEvent.passwordRecovery:
        navigator?.popUntil((route) => route.isFirst);
        navigator?.push(
          MaterialPageRoute(builder: (_) => const NewPasswordPage()),
        );
      default:
    }
  }

  void _onError(Object error) {
    // Sans réseau, la session est renouvelée plus tard : rien à signaler.
    if (error is! AuthException || error is AuthRetryableFetchException) return;
    Utils.showSnackBar(AuthService.message(error));
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return session == null
        ? const HomePage()
        : MainPage(key: ValueKey(session.user.id));
  }
}
