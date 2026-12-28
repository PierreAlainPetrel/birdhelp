import 'package:birdhelp/login_page.dart';
import 'package:birdhelp/services/auth_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:birdhelp/verify_email_page.dart';
import 'package:email_validator/email_validator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import 'main.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [_header(), _inputFields(), _loginInfo()],
          ),
        ),
      ),
    );
  }

  Column _header() {
    return Column(
      children: [
        Text(
          "Créer votre compte",
          style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
        ),
        Text("Quelques infos et c'est bon"),
      ],
    );
  }

  Form _inputFields() {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 10),
          TextFormField(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (email) =>
                email != null && !EmailValidator.validate(email)
                ? 'Entrer une adresse mail valide'
                : null,
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: "Votre email",
              fillColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              filled: true,
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 10),
          TextFormField(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) => value != null && value.length < 6
                ? 'Entrer 6 caractères minimum'
                : null,
            controller: passwordController,
            decoration: InputDecoration(
              hintText: "Votre mot de passe",
              fillColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              filled: true,
              prefixIcon: Icon(Icons.password_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            obscureText: true,
          ),
          SizedBox(height: 10),
          TextFormField(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) => value != passwordController.text
                ? "Mot de passe différent"
                : null,
            decoration: InputDecoration(
              hintText: "Confirmer votre mot de passe",
              fillColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              filled: true,
              prefixIcon: Icon(Icons.password_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            obscureText: true,
          ),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: signUp,
            style: ElevatedButton.styleFrom(
              shape: StadiumBorder(),
              padding: EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text("S'inscrire", style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
    );
  }

  Row _loginInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Déjà un compte ?"),
        TextButton(
          onPressed: () {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (context) => LoginPage()));
          },
          child: Text("Se connecter"),
        ),
      ],
    );
  }

  Future<void> signUp() async {
    final isValid = formKey.currentState!.validate();
    if (!isValid) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
    try {
      final email = emailController.text.trim();
      final created = await AuthService.signUp(email, passwordController.text);
      navigatorKey.currentState?.pop();
      if (!created) {
        Utils.showSnackBar("Un compte existe déjà avec cette adresse");
        return;
      }
      // Connecté d'office si la confirmation par email est désactivée.
      if (AuthService.session != null) return;
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => VerifyEmailPage(email: email)),
      );
    } on AuthException catch (e) {
      // Ferme seulement l'indicateur : l'utilisateur garde sa saisie.
      navigatorKey.currentState?.pop();
      Utils.showSnackBar(AuthService.message(e));
    }
  }
}
