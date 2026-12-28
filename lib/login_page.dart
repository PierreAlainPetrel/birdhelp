import 'package:birdhelp/forgot_password_page.dart';
import 'package:birdhelp/main.dart';
import 'package:birdhelp/services/auth_service.dart';
import 'package:birdhelp/signup_page.dart';
import 'package:birdhelp/utils.dart';
import 'package:birdhelp/verify_email_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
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
          child: Container(
            margin: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _header(),
                _inputFields(),
                if (AuthService.googleAvailable) _googleButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Column _header() {
    return Column(
      children: [
        const Text(
          "Se connecter",
          style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
        ),
        Image.asset("images/login/hello.gif"),
      ],
    );
  }

  Column _inputFields() {
    return Column(
      children: [
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: 'Adresse mail',
            fillColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            filled: true,
            prefixIcon: Icon(Icons.person),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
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
        const SizedBox(height: 10),
        ElevatedButton(
          onPressed: signIn,
          style: ElevatedButton.styleFrom(
            shape: StadiumBorder(),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          ),
          child: const Text("Se connecter", style: TextStyle(fontSize: 20)),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          child: Text(
            'Mot de passe oublié?',
            style: TextStyle(
              decoration: TextDecoration.underline,
              color: Theme.of(context).colorScheme.primary,
              fontSize: 20,
            ),
          ),
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => ForgotPasswordPage())),
        ),
        _loginInfo(),
        const SizedBox(height: 10),
        if (AuthService.googleAvailable)
          const Text("Ou", style: TextStyle(fontStyle: FontStyle.italic)),
      ],
    );
  }

  Row _loginInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Pas encore de compte ?"),
        TextButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (BuildContext context) {
                  return const SignUpPage();
                },
              ),
            );
          },
          child: Text("S'inscrire"),
        ),
      ],
    );
  }

  Widget _googleButton() => OutlinedButton.icon(
    onPressed: _signInWithGoogle,
    icon: const FaIcon(FontAwesomeIcons.google, color: Color(0xffDF4A32)),
    label: const Text("Continuer avec Google"),
  );

  Future<void> _signInWithGoogle() async {
    try {
      if (!await AuthService.signInWithGoogle()) return;
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
    } catch (e) {
      debugPrint("Connexion Google : $e");
      Utils.showSnackBar("La connexion avec Google a échoué");
    }
  }

  Future<void> signIn() async {
    final email = emailController.text.trim();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );
    try {
      await AuthService.signIn(email, passwordController.text);
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
    } on AuthException catch (e) {
      // Ferme seulement l'indicateur : l'utilisateur garde sa saisie.
      navigatorKey.currentState?.pop();
      Utils.showSnackBar(AuthService.message(e));
      if (e.code == "email_not_confirmed") {
        navigatorKey.currentState?.push(
          MaterialPageRoute(builder: (_) => VerifyEmailPage(email: email)),
        );
      }
    }
  }
}
