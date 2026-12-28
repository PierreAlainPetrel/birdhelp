import 'dart:async';

import 'package:birdhelp/services/auth_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

/// Affichée après l'inscription. Le lien reçu par email connecte l'utilisateur
/// et ferme cet écran.
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key, required this.email});

  final String email;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  bool _canResend = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _waitBeforeResend();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Supabase refuse deux envois à moins d'une minute.
  void _waitBeforeResend() {
    _canResend = false;
    _timer = Timer(
      const Duration(seconds: 60),
      () => setState(() => _canResend = true),
    );
  }

  Future<void> _resend() async {
    setState(_waitBeforeResend);
    try {
      await AuthService.resendConfirmation(widget.email);
      Utils.showSnackBar("Email envoyé", color: Colors.green);
    } on AuthException catch (e) {
      Utils.showSnackBar(AuthService.message(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vérifiez vos mails")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              "Ouvrez sur ce téléphone le lien envoyé à ${widget.email}",
              style: const TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            ElevatedButton.icon(
              onPressed: _canResend ? _resend : null,
              icon: const Icon(Icons.email),
              label: const Text("Renvoyer l'email"),
            ),
          ],
        ),
      ),
    );
  }
}
