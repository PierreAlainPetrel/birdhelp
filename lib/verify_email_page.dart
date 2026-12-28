import 'dart:async';

import 'package:birdhelp/main_page.dart';
import 'package:birdhelp/models/helper.dart';
import 'package:birdhelp/services/auth_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

/// Bloque l'accès à l'application tant que l'email n'est pas vérifié.
class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  bool _canResend = false;
  bool _verified = FirebaseAuth.instance.currentUser!.emailVerified;
  Timer? _checkTimer;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    if (_verified) return;
    _sendEmail();
    _checkTimer = Timer.periodic(const Duration(seconds: 3), (_) => _check());
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    _resendTimer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    try {
      await FirebaseAuth.instance.currentUser?.reload();
    } on FirebaseAuthException {
      return; // Nouvel essai au prochain passage.
    }
    final user = FirebaseAuth.instance.currentUser;
    if (!mounted || user == null || !user.emailVerified) return;
    _checkTimer?.cancel();
    setState(() => _verified = true);
  }

  Future<void> _sendEmail() async {
    setState(() => _canResend = false);
    try {
      await FirebaseAuth.instance.currentUser!.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      Utils.showSnackBar(e.message);
    }
    if (!mounted) return;
    _resendTimer = Timer(
      const Duration(seconds: 30),
      () => setState(() => _canResend = true),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_verified) {
      final user = FirebaseAuth.instance.currentUser!;
      return MainPage(
        helper: Helper(firstName: user.displayName, email: user.email),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text("Vérifiez vos mails")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            const Text(
              "Un email de vérification a été envoyé",
              style: TextStyle(fontSize: 20),
              textAlign: TextAlign.center,
            ),
            ElevatedButton.icon(
              onPressed: _canResend ? _sendEmail : null,
              icon: const Icon(Icons.email),
              label: const Text("Renvoyer l'email"),
            ),
            const TextButton(
              onPressed: AuthService.signOut,
              child: Text("Annuler"),
            ),
          ],
        ),
      ),
    );
  }
}
