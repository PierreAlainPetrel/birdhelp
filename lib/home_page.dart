import 'package:birdhelp/login_page.dart';
import 'package:birdhelp/signup_page.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Image.asset('images/welcome/croco.gif'),
              const Text(
                "Vous sauvez des animaux",
                style: TextStyle(color: Colors.green, fontSize: 22),
              ),
              Container(
                margin: const EdgeInsets.all(10),
                child: const Text(
                  "Notre service recueille la position des animaux blessés, morts ou perdus. Face aux décès massifs de goélands, les autorités recommandent de ne pas s'approcher des animaux morts.",
                  style: TextStyle(color: Colors.black, fontSize: 14),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton(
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
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (BuildContext context) {
                            return const LoginPage();
                          },
                        ),
                      );
                    },
                    child: Text("Se connecter"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
