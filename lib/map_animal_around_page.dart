import 'dart:math';

import 'package:birdhelp/map_tiles.dart';
import 'package:birdhelp/models/fiche_retour.dart';
import 'package:birdhelp/services/location_service.dart';
import 'package:birdhelp/services/remote_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapAnimalAround extends StatefulWidget {
  const MapAnimalAround({
    super.key,
    this.service,
    this.locate = getCurrentPosition,
  });

  final RemoteService? service;
  final Future<LatLng> Function() locate;

  @override
  State<MapAnimalAround> createState() => _MapAnimalAroundState();
}

class _MapAnimalAroundState extends State<MapAnimalAround> {
  late final _service = widget.service ?? RemoteService();
  final _mapController = MapController();

  double _radius = 2000;
  LatLng? _position;
  String? _error;
  List<FichesRetour> _fiches = [];
  bool _loading = false;

  /// Numéro de la dernière recherche : une réponse en retard est ignorée.
  int _search = 0;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    setState(() => _error = null);
    try {
      final position = await widget.locate();
      if (!mounted) return;
      setState(() => _position = position);
      await _loadFiches();
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e is LocationException
            ? e.message
            : "Position introuvable.",
      );
    }
  }

  Future<void> _loadFiches() async {
    final search = ++_search;
    setState(() => _loading = true);
    var fiches = <FichesRetour>[];
    try {
      fiches = await _service.getFicheRetourByRadius(_position!, _radius);
    } on ApiException catch (e) {
      if (mounted && search == _search) Utils.showSnackBar(e.message);
    }
    if (!mounted || search != _search) return;
    setState(() {
      _fiches = fiches;
      _loading = false;
    });
  }

  void _changeRadius(double radius) {
    setState(() => _radius = radius);
    _mapController.move(_position!, _zoomFor(radius));
    _loadFiches();
  }

  /// Zoom auquel le cercle de recherche tient à l'écran.
  static double _zoomFor(double radius) => 13 - log(radius / 2000) / ln2;

  static String _formatRadius(double radius) => "${(radius / 1000).round()} km";

  @override
  Widget build(BuildContext context) {
    final position = _position;
    return Column(
      children: [
        AppBar(
          primary: false,
          automaticallyImplyLeading: false,
          title: const Text("Animaux proches"),
          actions: [
            IconButton(
              tooltip: "Rayon et légende",
              onPressed: position == null ? null : _showSettings,
              icon: const Icon(Icons.tune),
            ),
          ],
        ),
        Expanded(child: position == null ? _waiting() : _map(position)),
      ],
    );
  }

  Widget _waiting() {
    if (_error == null) return const Center(child: CircularProgressIndicator());
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_error!, textAlign: TextAlign.center),
          TextButton(onPressed: _locate, child: const Text("Réessayer")),
        ],
      ),
    );
  }

  Widget _map(LatLng position) {
    final radius = _formatRadius(_radius);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            _loading
                ? "Recherche en cours…"
                : _fiches.isEmpty
                ? "Aucun animal signalé à moins de $radius"
                : "${_fiches.length} signalement(s) à moins de $radius",
          ),
        ),
        Expanded(
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: position,
              initialZoom: _zoomFor(_radius),
            ),
            children: [
              openStreetMapTiles(),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: position,
                    color: Colors.blue.withValues(alpha: 0.15),
                    borderColor: Colors.blue,
                    borderStrokeWidth: 2,
                    useRadiusInMeter: true,
                    radius: _radius,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: position,
                    child: const Icon(
                      Icons.circle,
                      color: Colors.blue,
                      size: 20,
                    ),
                  ),
                  for (final fiche in _fiches)
                    Marker(
                      key: ValueKey(fiche.id),
                      point: fiche.position,
                      width: 44,
                      height: 44,
                      child: IconButton(
                        onPressed: () => _showFiche(fiche),
                        icon: Utils.animalIcon(
                          fiche.category,
                          color: Utils.statusColor(fiche.healthStatus),
                          size: 22,
                        ),
                      ),
                    ),
                ],
              ),
              openStreetMapAttribution(),
            ],
          ),
        ),
      ],
    );
  }

  void _showSettings() {
    var radius = _radius;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Text("Rayon de recherche : ${_formatRadius(radius)}"),
                Slider(
                  value: radius,
                  min: 1000,
                  max: 200000,
                  divisions: 199,
                  label: _formatRadius(radius),
                  onChanged: (value) => setSheetState(() => radius = value),
                  // Une seule recherche, quand le curseur est relâché.
                  onChangeEnd: _changeRadius,
                ),
                const Text("Couleurs"),
                const Wrap(
                  spacing: 12,
                  children: [
                    Text("Blessé", style: TextStyle(color: Colors.amber)),
                    Text("Errant", style: TextStyle(color: Colors.blue)),
                    Text("Maltraité", style: TextStyle(color: Colors.red)),
                    Text("Mort", style: TextStyle(color: Colors.black)),
                  ],
                ),
                const Text("Animaux"),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    for (final category in Utils.animalIcons.keys)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          Utils.animalIcon(category, size: 18),
                          Text(category),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showFiche(FichesRetour fiche) {
    final date = MaterialLocalizations.of(context).formatShortDate(fiche.date);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Utils.animalIcon(fiche.category),
                title: Text(fiche.category),
                subtitle: Text(date),
              ),
              if (fiche.photo != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: Image.network(
                    fiche.photo!,
                    errorBuilder: (_, _, _) => const Text("Photo indisponible"),
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.monitor_heart),
                title: Text(fiche.healthStatus),
              ),
              ListTile(
                leading: const Icon(Icons.palette),
                title: Text(fiche.animal.color),
              ),
              ListTile(
                leading: const Icon(Icons.description),
                title: Text(fiche.description),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(fiche.helper.firstName ?? "Anonyme"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
