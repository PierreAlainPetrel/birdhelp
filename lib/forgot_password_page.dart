import 'package:birdhelp/utils.dart';
import 'package:email_validator/email_validator.dart';
import 'package:birdhelp/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;
import 'package:material_ui/material_ui.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Réinitialiser le mot de passe")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Recevoir un email de réinitialisation de mot de passe",
                style: TextStyle(fontSize: 20),
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: emailController,
                cursorColor: Colors.green,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(labelText: "Email"),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (email) =>
                    email != null && !EmailValidator.validate(email)
                    ? 'Entrer un email valide'
                    : null,
              ),
              SizedBox(height: 10),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size.fromHeight(50),
                ),
                onPressed: resetPassword,
                icon: Icon(Icons.email_outlined),
                label: Text("Réinitialiser le mot de passe"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> resetPassword() async {
    if (!formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    try {
      await AuthService.sendPasswordReset(emailController.text.trim());
      Utils.showSnackBar(
        'Si un compte existe, un email a été envoyé',
        color: Colors.green,
      );
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthException catch (e) {
      Utils.showSnackBar(AuthService.message(e));
      if (mounted) Navigator.of(context).pop();
    }
  }
}
