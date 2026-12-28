import 'package:birdhelp/models/helper.dart';
import 'package:latlong2/latlong.dart';

/// Signalement envoyé à l'API (création et modification).
class Fiche {
  const Fiche({
    this.id,
    required this.helper,
    required this.categoryId,
    required this.healthStatusId,
    required this.position,
    required this.date,
    required this.color,
    required this.description,
    this.photo,
  });

  final int? id;
  final Helper helper;
  final int categoryId;
  final int healthStatusId;
  final LatLng position;
  final DateTime date;
  final String color;
  final String description;

  /// `null` lors d'une modification : la photo existante est conservée.
  final String? photo;

  Map<String, dynamic> toJson() => {
    "id": id,
    "helper": helper.toJson(),
    "Animal": categoryId,
    "category": categoryId,
    // L'API attend [longitude, latitude].
    "geographicCoordinate": [position.longitude, position.latitude],
    "date": date.toIso8601String(),
    "photo": photo,
    "healthstatus": healthStatusId,
    "description": description,
    "color": color,
  };
}
