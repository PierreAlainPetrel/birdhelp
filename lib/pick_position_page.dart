import 'package:birdhelp/map_tiles.dart';
import 'package:birdhelp/services/location_service.dart';
import 'package:birdhelp/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Choix d'une position sur la carte. Renvoie un [LatLng] à l'écran appelant.
class PickPositionPage extends StatefulWidget {
  const PickPositionPage({
    super.key,
    this.initial,
    this.locate = getCurrentPosition,
  });

  final LatLng? initial;
  final Future<LatLng> Function() locate;

  @override
  State<PickPositionPage> createState() => _PickPositionPageState();
}

class _PickPositionPageState extends State<PickPositionPage> {
  /// Centre de la France, utilisé si la position est indisponible.
  static const _fallback = LatLng(46.6, 2.4);

  late LatLng? _selected = widget.initial;
  late LatLng? _center = widget.initial;
  double _zoom = 17;

  @override
  void initState() {
    super.initState();
    if (_center == null) _locate();
  }

  Future<void> _locate() async {
    LatLng? position;
    try {
      position = await widget.locate();
    } catch (e) {
      Utils.showSnackBar(
        e is LocationException ? e.message : "Position introuvable.",
      );
    }
    if (!mounted) return;
    setState(() {
      _selected = position;
      _center = position ?? _fallback;
      if (position == null) _zoom = 5;
    });
  }

  @override
  Widget build(BuildContext context) {
    final center = _center, selected = _selected;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Localiser l'animal"),
        actions: [
          IconButton(
            tooltip: "Valider",
            icon: const Icon(Icons.check),
            onPressed: selected == null
                ? null
                : () => Navigator.of(context).pop(selected),
          ),
        ],
      ),
      body: center == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text("Touchez la carte pour placer l'animal"),
                ),
                Expanded(
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: center,
                      initialZoom: _zoom,
                      onTap: (_, point) => setState(() => _selected = point),
                    ),
                    children: [
                      openStreetMapTiles(),
                      if (selected != null)
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: selected,
                              width: 40,
                              height: 40,
                              // La pointe de l'icône indique la position.
                              alignment: Alignment.topCenter,
                              child: const Icon(
                                Icons.location_on,
                                color: Colors.red,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                      openStreetMapAttribution(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
