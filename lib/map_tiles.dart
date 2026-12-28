import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

/// Fond de carte OpenStreetMap, avec l'identifiant demandé par leurs règles.
TileLayer openStreetMapTiles() => TileLayer(
  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
  userAgentPackageName: "com.example.birdhelp",
);

/// Mention obligatoire pour l'utilisation des cartes OpenStreetMap.
Widget openStreetMapAttribution() => const Align(
  alignment: Alignment.bottomRight,
  child: ColoredBox(
    color: Colors.white70,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        "© contributeurs OpenStreetMap",
        style: TextStyle(fontSize: 11, color: Colors.black),
      ),
    ),
  ),
);
