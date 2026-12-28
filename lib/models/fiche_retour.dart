import 'package:latlong2/latlong.dart';

/// Signalement lu dans la base.
class FichesRetour {
  const FichesRetour({
    required this.id,
    required this.category,
    required this.healthStatus,
    required this.color,
    required this.description,
    required this.date,
    required this.position,
    this.authorName,
    this.photoPath,
    this.photoUrl,
  });

  final int id;
  final String category;
  final String healthStatus;
  final String color;
  final String description;
  final DateTime date;
  final LatLng position;
  final String? authorName;

  /// Chemin du fichier, et adresse temporaire pour l'afficher.
  final String? photoPath;
  final String? photoUrl;

  factory FichesRetour.fromJson(Map<String, dynamic> json, {String? photoUrl}) {
    // La recherche par rayon préfixe ces colonnes par « report_ ».
    final latitude = json["report_latitude"] ?? json["latitude"];
    final longitude = json["report_longitude"] ?? json["longitude"];
    return FichesRetour(
      id: json["id"],
      category: json["category"],
      healthStatus: json["health_status"],
      color: json["color"],
      description: json["description"],
      date: DateTime.parse(json["created_at"]).toLocal(),
      position: LatLng(
        // Un nombre rond arrive sous forme d'entier.
        (latitude as num).toDouble(),
        (longitude as num).toDouble(),
      ),
      authorName: json["author_name"],
      photoPath: json["photo_path"],
      photoUrl: photoUrl,
    );
  }
}
