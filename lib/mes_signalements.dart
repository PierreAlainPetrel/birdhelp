import 'package:birdhelp/fiche_form_page.dart';
import 'package:birdhelp/models/fiche_retour.dart';
import 'package:birdhelp/models/helper.dart';
import 'package:birdhelp/services/remote_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class MesSignalements extends StatefulWidget {
  const MesSignalements({super.key, required this.helper, this.service});

  final Helper helper;
  final RemoteService? service;

  @override
  State<MesSignalements> createState() => _MesSignalementsState();
}

class _MesSignalementsState extends State<MesSignalements> {
  late final _service = widget.service ?? RemoteService();

  List<FichesRetour>? _fiches;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final fiches = await _service.getAllFichesByUserMail(
        widget.helper.email!,
      );
      if (!mounted) return;
      setState(() {
        _fiches = fiches;
        _error = null;
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _edit(FichesRetour fiche) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FicheFormPage(helper: widget.helper, fiche: fiche),
      ),
    );
    if (updated == true) _load();
  }

  Future<void> _delete(FichesRetour fiche) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Suppression définitive"),
        content: const Text("Ce signalement sera supprimé définitivement."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Annuler"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Supprimer"),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _service.deleteFicheById(fiche.id, widget.helper.email!);
      if (!mounted) return;
      setState(() => _fiches!.remove(fiche));
      Utils.showSnackBar("Signalement supprimé", color: Colors.green);
    } on ApiException catch (e) {
      Utils.showSnackBar(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mes signalements")),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    final fiches = _fiches;
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            TextButton(onPressed: _load, child: const Text("Réessayer")),
          ],
        ),
      );
    }
    if (fiches == null) return const Center(child: CircularProgressIndicator());
    if (fiches.isEmpty) {
      return const Center(child: Text("Pas de signalement pour l'instant"));
    }
    return ListView.separated(
      itemCount: fiches.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (_, index) => _tile(fiches[index]),
    );
  }

  Widget _tile(FichesRetour fiche) {
    return Slidable(
      key: ValueKey(fiche.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => _edit(fiche),
            backgroundColor: const Color(0xFF7BC043),
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: "Modifier",
          ),
          SlidableAction(
            onPressed: (_) => _delete(fiche),
            backgroundColor: const Color(0xFFFE4A49),
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: "Supprimer",
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 28,
          foregroundImage: fiche.photo == null
              ? null
              : NetworkImage(fiche.photo!),
          child: Utils.animalIcon(fiche.category),
        ),
        title: Text(fiche.category),
        subtitle: Text(fiche.description),
        onTap: () => _edit(fiche),
      ),
    );
  }
}
