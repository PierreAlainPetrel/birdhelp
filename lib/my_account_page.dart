import 'package:birdhelp/mes_signalements.dart';
import 'package:birdhelp/models/helper.dart';
import 'package:birdhelp/services/auth_service.dart';
import 'package:birdhelp/services/remote_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:material_ui/material_ui.dart';

class MyAccountPage extends StatefulWidget {
  const MyAccountPage({super.key, required this.helper});

  final Helper helper;

  @override
  State<MyAccountPage> createState() => _MyAccountPageState();
}

class _MyAccountPageState extends State<MyAccountPage> {
  int? _count;

  @override
  void initState() {
    super.initState();
    _loadCount();
  }

  Future<void> _loadCount() async {
    try {
      final count = await RemoteService().countFiche(widget.helper.email!);
      if (mounted) setState(() => _count = count);
    } on ApiException {
      // Le nombre est accessoire : le bouton reste utilisable sans lui.
    }
  }

  Future<void> _openReports() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MesSignalements(helper: widget.helper)),
    );
    _loadCount();
  }

  Future<void> _signOut() async {
    try {
      await AuthService.signOut();
    } catch (e) {
      Utils.showSnackBar("La déconnexion a échoué");
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = ElevatedButton.styleFrom(
      minimumSize: const Size.fromHeight(50),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 16,
        children: [
          Text("Mon compte", style: Theme.of(context).textTheme.headlineMedium),
          Text(widget.helper.email ?? ""),
          ElevatedButton.icon(
            style: style,
            icon: const Icon(Icons.emergency_outlined),
            label: Text(
              _count == null
                  ? "Mes signalements"
                  : "Mes signalements ($_count)",
            ),
            onPressed: _openReports,
          ),
          ElevatedButton.icon(
            style: style,
            icon: const Icon(Icons.logout),
            label: const Text("Déconnexion"),
            onPressed: _signOut,
          ),
        ],
      ),
    );
  }
}
