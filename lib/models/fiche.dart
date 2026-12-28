import 'package:latlong2/latlong.dart';

/// Signalement envoyé à la base (création et modification). L'auteur et la
/// date sont remplis par la base.
class Fiche {
  const Fiche({
    this.id,
    required this.categoryId,
    required this.healthStatusId,
    required this.position,
    required this.color,
    required this.description,
    this.photoPath,
  });

  final int? id;
  final int categoryId;
  final int healthStatusId;
  final LatLng position;
  final String color;
  final String description;

  /// `null` lors d'une modification : la photo existante est conservée.
  final String? photoPath;

  Map<String, dynamic> toJson() => {
    "category_id": categoryId,
    "health_status_id": healthStatusId,
    // Longitude puis latitude.
    "location": "SRID=4326;POINT(${position.longitude} ${position.latitude})",
    "color": color,
    "description": description,
    "photo_path": ?photoPath,
  };
}
