import 'package:birdhelp/models/animals.dart';
import 'package:birdhelp/models/helper.dart';
import 'package:latlong2/latlong.dart';

/// Signalement renvoyé par l'API.
class FichesRetour {
  const FichesRetour({
    required this.id,
    required this.helper,
    required this.animal,
    required this.healthStatus,
    required this.category,
    required this.date,
    required this.position,
    this.photo,
    this.description = "",
  });

  final int id;
  final Helper helper;
  final Animals animal;
  final String healthStatus;
  final String category;
  final DateTime date;
  final LatLng position;
  final String? photo;
  final String description;

  factory FichesRetour.fromJson(Map<String, dynamic> json) {
    final photo = json["photo"] as String?;
    final coordinates = json["coordinates"] as Map<String, dynamic>;
    return FichesRetour(
      id: json["id"],
      helper: Helper.fromJson(json["helper"]),
      animal: Animals.fromJson(json["animal"]),
      healthStatus: json["healthStatus"],
      category: json["category"],
      date: DateTime.parse(json["date"]),
      position: LatLng(
        // PHP écrit 48.0 sous la forme 48 : un int côté Dart.
        (coordinates["latitude"] as num).toDouble(),
        (coordinates["longitude"] as num).toDouble(),
      ),
      photo: photo != null && photo.startsWith("http") ? photo : null,
      description: json["description"] ?? "",
    );
  }
}
