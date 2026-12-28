import 'package:birdhelp/login_page.dart';
import 'package:birdhelp/utils.dart';
import 'package:email_validator/email_validator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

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
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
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
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      // Ferme seulement l'indicateur : l'utilisateur garde sa saisie.
      navigatorKey.currentState?.pop();
      Utils.showSnackBar(e.message);
    }
  }
}
