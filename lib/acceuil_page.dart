import 'package:birdhelp/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class AcceuilPage extends StatelessWidget {
  const AcceuilPage({super.key});

  static final _bugForm = Uri.parse(
    "https://docs.google.com/forms/d/e/1FAIpQLSdTVdWVcQAK6M-qoOrHQItZ5TUuxriq3I-iePYrweIFzKeiEQ/viewform?usp=sf_link",
  );
  static final _ideaForm = Uri.parse(
    "https://docs.google.com/forms/d/e/1FAIpQLSe_E1Ax-WwK2U2bze3JeFmIdw8GddvLtIoClf_iRRG5R5E-ng/viewform?usp=sf_link",
  );

  Future<void> _open(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      Utils.showSnackBar("Impossible d'ouvrir le lien");
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 16,
        children: [
          Text("Accueil", style: Theme.of(context).textTheme.headlineMedium),
          ElevatedButton.icon(
            onPressed: () => _open(_bugForm),
            icon: const Icon(Icons.bug_report),
            label: const Text("Rapporter un bug"),
          ),
          ElevatedButton.icon(
            onPressed: () => _open(_ideaForm),
            icon: const Icon(Icons.lightbulb_outline),
            label: const Text("Suggérer une amélioration"),
          ),
        ],
      ),
    );
  }
}
