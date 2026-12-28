import 'package:birdhelp/acceuil_page.dart';
import 'package:birdhelp/fiche_form_page.dart';
import 'package:birdhelp/map_animal_around_page.dart';
import 'package:birdhelp/models/helper.dart';
import 'package:birdhelp/my_account_page.dart';
import 'package:material_ui/material_ui.dart';

/// Écran principal : une barre de navigation et un onglet par page.
class MainPage extends StatefulWidget {
  const MainPage({super.key, required this.helper});

  final Helper helper;

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  static const _formTab = 2;

  int _index = 1;
  bool _formOpened = false;

  /// Change après chaque envoi pour repartir d'un formulaire vide.
  int _formVersion = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Gardé en mémoire : la saisie survit à un changement d'onglet.
            if (_formOpened)
              Offstage(
                offstage: _index != _formTab,
                child: FicheFormPage(
                  key: ValueKey(_formVersion),
                  helper: widget.helper,
                  onCreated: () => setState(() => _formVersion++),
                ),
              ),
            if (_index != _formTab)
              Positioned.fill(
                child: switch (_index) {
                  0 => MyAccountPage(helper: widget.helper),
                  3 => const MapAnimalAround(),
                  _ => const AcceuilPage(),
                },
              ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() {
          _index = index;
          if (index == _formTab) _formOpened = true;
        }),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.person), label: "Compte"),
          NavigationDestination(icon: Icon(Icons.home), label: "Accueil"),
          NavigationDestination(
            icon: Icon(Icons.add_circle),
            label: "Signaler",
          ),
          NavigationDestination(icon: Icon(Icons.gps_fixed), label: "Carte"),
        ],
      ),
    );
  }
}
