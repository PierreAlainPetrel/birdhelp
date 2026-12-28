import 'dart:io';

import 'package:birdhelp/models/categories.dart';
import 'package:birdhelp/models/fiche.dart';
import 'package:birdhelp/models/fiche_retour.dart';
import 'package:birdhelp/models/health_status.dart';
import 'package:birdhelp/pick_position_page.dart';
import 'package:birdhelp/services/photo_service.dart';
import 'package:birdhelp/services/remote_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

/// Formulaire de signalement. Sans [fiche] il crée un signalement ; avec, il
/// le modifie et renvoie `true` à l'écran appelant.
class FicheFormPage extends StatefulWidget {
  const FicheFormPage({
    super.key,
    this.fiche,
    this.onCreated,
    this.service,
    this.upload = uploadPhoto,
  });

  final FichesRetour? fiche;
  final VoidCallback? onCreated;
  final RemoteService? service;
  final Future<String> Function(File) upload;

  @override
  State<FicheFormPage> createState() => _FicheFormPageState();
}

class _FicheFormPageState extends State<FicheFormPage> {
  late final _service = widget.service ?? RemoteService();
  late final _color = TextEditingController(text: widget.fiche?.color);
  late final _description = TextEditingController(
    text: widget.fiche?.description,
  );

  late LatLng? _position = widget.fiche?.position;
  List<Categories>? _categories;
  List<HealthStatus>? _statuses;
  int? _categoryId;
  int? _statusId;
  File? _image;

  /// Chemin de [_image] une fois envoyée : un nouvel essai la réutilise.
  String? _photoPath;
  String? _error;
  bool _sending = false;

  bool get _isUpdate => widget.fiche != null;

  @override
  void initState() {
    super.initState();
    _loadChoices();
  }

  @override
  void dispose() {
    _color.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _loadChoices() async {
    setState(() => _error = null);
    try {
      final (categories, statuses) = await (
        _service.getCategories(),
        _service.getStatus(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _statuses = statuses;
        for (final item in categories) {
          if (item.name == widget.fiche?.category) _categoryId = item.id;
        }
        for (final item in statuses) {
          if (item.status == widget.fiche?.healthStatus) _statusId = item.id;
        }
      });
    } on ParallelWaitError {
      if (mounted) {
        setState(() => _error = "Impossible de charger le formulaire.");
      }
    }
  }

  Future<void> _pickPosition() async {
    final position = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(builder: (_) => PickPositionPage(initial: _position)),
    );
    if (position != null && mounted) setState(() => _position = position);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 75,
      );
      if (image != null && mounted) {
        setState(() {
          _image = File(image.path);
          _photoPath = null;
        });
      }
    } catch (e) {
      Utils.showSnackBar("Photo inaccessible : vérifiez les autorisations.");
    }
  }

  List<String> get _missing => [
    if (_position == null) "la position",
    if (_categoryId == null) "la catégorie",
    if (_statusId == null) "l'état de santé",
    if (_color.text.trim().isEmpty) "la couleur",
    if (_description.text.trim().isEmpty) "la description",
  ];

  Future<void> _submit() async {
    final missing = _missing;
    if (missing.isNotEmpty) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Informations manquantes"),
          content: Text("Il manque : ${missing.join(", ")}."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Compris"),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _sending = true);
    try {
      final image = _image;
      if (image != null) _photoPath ??= await widget.upload(image);
      final fiche = Fiche(
        id: widget.fiche?.id,
        categoryId: _categoryId!,
        healthStatusId: _statusId!,
        position: _position!,
        color: _color.text.trim(),
        description: _description.text.trim(),
        photoPath: _photoPath,
      );
      if (_isUpdate) {
        await _service.updateFiche(
          fiche,
          oldPhotoPath: widget.fiche!.photoPath,
        );
        if (!mounted) return;
        Utils.showSnackBar("Signalement modifié", color: Colors.green);
        Navigator.of(context).pop(true);
      } else {
        await _service.postFiche(fiche);
        if (!mounted) return;
        await _showThanks();
        widget.onCreated?.call();
      }
    } on ApiException catch (e) {
      Utils.showSnackBar(e.message);
    } catch (e) {
      Utils.showSnackBar("L'envoi de la photo a échoué.");
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _showThanks() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Signalement envoyé"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Image.asset("images/ambulance.gif")),
          const SizedBox(height: 12),
          const Text("Merci beaucoup d'avoir signalé cet animal."),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Fermer"),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final form = _form(context);
    if (!_isUpdate) return Material(child: form);
    return Scaffold(
      appBar: AppBar(title: const Text("Modifier le signalement")),
      body: SafeArea(child: form),
    );
  }

  Widget _form(BuildContext context) {
    final categories = _categories, statuses = _statuses;
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            TextButton(onPressed: _loadChoices, child: const Text("Réessayer")),
          ],
        ),
      );
    }
    if (categories == null || statuses == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final position = _position;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (!_isUpdate)
            Text(
              "Signaler un animal en difficulté",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          OutlinedButton.icon(
            onPressed: _pickPosition,
            icon: const Icon(Icons.pin_drop),
            label: Text(
              position == null
                  ? "Placer l'animal sur la carte"
                  : "Position : ${position.latitude.toStringAsFixed(5)}, "
                        "${position.longitude.toStringAsFixed(5)}",
            ),
          ),
          DropdownButtonFormField<int>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: "Catégorie"),
            items: [
              for (final item in categories)
                DropdownMenuItem(value: item.id, child: Text(item.name)),
            ],
            onChanged: (id) => _categoryId = id,
          ),
          DropdownButtonFormField<int>(
            initialValue: _statusId,
            decoration: const InputDecoration(labelText: "État de santé"),
            items: [
              for (final item in statuses)
                DropdownMenuItem(value: item.id, child: Text(item.status)),
            ],
            onChanged: (id) => _statusId = id,
          ),
          TextField(
            controller: _color,
            maxLength: 255,
            decoration: const InputDecoration(labelText: "Couleur de l'animal"),
          ),
          TextField(
            controller: _description,
            maxLength: 2000,
            minLines: 1,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: "Description de la situation",
            ),
          ),
          const Text("Photo de l'animal (conseillée)"),
          _photo(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: () => _pickImage(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text("Appareil photo"),
              ),
              TextButton.icon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.image),
                label: const Text("Galerie"),
              ),
            ],
          ),
          FilledButton.icon(
            // Désactivé pendant l'envoi pour éviter les doublons.
            onPressed: _sending ? null : _submit,
            icon: const Icon(Icons.monitor_heart),
            label: Text(
              _sending
                  ? "Envoi en cours…"
                  : _isUpdate
                  ? "Enregistrer"
                  : "Je signale",
            ),
          ),
        ],
      ),
    );
  }

  Widget _photo() {
    final image = _image, url = widget.fiche?.photoUrl;
    if (image == null && url == null) {
      return const Text("Pas d'image sélectionnée");
    }
    return SizedBox(
      height: 220,
      child: image != null
          ? Image.file(image)
          : Image.network(
              url!,
              errorBuilder: (_, _, _) =>
                  const Center(child: Text("Photo indisponible")),
            ),
    );
  }
}
