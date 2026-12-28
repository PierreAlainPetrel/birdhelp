import 'package:birdhelp/services/auth_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

/// Ouverte par le lien « mot de passe oublié » reçu par email.
class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({super.key});

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _password = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_password.text.length < 6) {
      Utils.showSnackBar("Entrer 6 caractères minimum");
      return;
    }
    setState(() => _sending = true);
    try {
      await AuthService.updatePassword(_password.text);
      Utils.showSnackBar("Mot de passe modifié", color: Colors.green);
      if (mounted) Navigator.of(context).pop();
    } on AuthException catch (e) {
      Utils.showSnackBar(AuthService.message(e));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nouveau mot de passe")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Votre nouveau mot de passe",
              ),
            ),
            FilledButton(
              onPressed: _sending ? null : _save,
              child: const Text("Enregistrer"),
            ),
          ],
        ),
      ),
    );
  }
}
