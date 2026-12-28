import 'package:birdhelp/models/categories.dart';
import 'package:birdhelp/models/fiche.dart';
import 'package:birdhelp/models/fiche_retour.dart';
import 'package:birdhelp/models/health_status.dart';
import 'package:birdhelp/services/photo_service.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Toutes les lectures et écritures de données passent par cette classe.
/// Chaque méthode lève une [ApiException] en cas d'échec : c'est à l'écran de
/// l'afficher. Les droits sont vérifiés par la base, pas ici.
class RemoteService {
  RemoteService({SupabaseClient? client, String? userId})
    : _client = client ?? Supabase.instance.client,
      _givenUserId = userId;

  final SupabaseClient _client;
  final String? _givenUserId;

  static const _timeout = Duration(seconds: 15);
  static const _photoLifetimeSeconds = 3600;

  String get _userId => _givenUserId ?? _client.auth.currentUser!.id;

  Future<List<Categories>> getCategories() => _run(() async {
    final rows = await _client
        .from("categories")
        .select()
        .order("id", ascending: true);
    return rows.map(Categories.fromJson).toList();
  });

  Future<List<HealthStatus>> getStatus() => _run(() async {
    final rows = await _client
        .from("health_statuses")
        .select()
        .order("id", ascending: true);
    return rows.map(HealthStatus.fromJson).toList();
  });

  /// Signalements de l'utilisateur connecté, du plus récent au plus ancien.
  Future<List<FichesRetour>> getMyFiches() => _run(() async {
    final rows = await _client
        .from("report_details")
        .select()
        .eq("author_id", _userId)
        .order("created_at", ascending: false);
    return _withPhotos(rows);
  });

  Future<List<FichesRetour>> getFicheRetourByRadius(
    LatLng position,
    double radiusMeter,
  ) => _run(() async {
    final rows = await _client.rpc<List<dynamic>>(
      "reports_within",
      params: {
        "latitude": position.latitude,
        "longitude": position.longitude,
        "radius_m": radiusMeter,
      },
    );
    return _withPhotos(rows.cast());
  });

  Future<int> countMyFiches() => _run(
    () => _client
        .from("reports")
        .count(CountOption.exact)
        .eq("author_id", _userId),
  );

  Future<void> postFiche(Fiche fiche) =>
      _run(() => _client.from("reports").insert(fiche.toJson()));

  /// [oldPhotoPath] est effacée si [fiche] apporte une nouvelle photo.
  Future<void> updateFiche(Fiche fiche, {String? oldPhotoPath}) async {
    await _run(() async {
      final rows = await _client
          .from("reports")
          .update(fiche.toJson())
          .eq("id", fiche.id!)
          .select("id");
      _checkFound(rows);
    });
    if (fiche.photoPath != null) await _deletePhoto(oldPhotoPath);
  }

  Future<void> deleteFiche(FichesRetour fiche) async {
    await _run(() async {
      final rows = await _client
          .from("reports")
          .delete()
          .eq("id", fiche.id)
          .select("id");
      _checkFound(rows);
    });
    await _deletePhoto(fiche.photoPath);
  }

  /// Un échec laisse seulement un fichier inutile : il n'est pas signalé.
  Future<void> _deletePhoto(String? path) async {
    if (path == null) return;
    try {
      await _client.storage.from(photoBucket).remove([path]).timeout(_timeout);
    } on Exception {
      return;
    }
  }

  /// La base ignore sans erreur les lignes que l'on n'a pas le droit de
  /// toucher : une réponse vide veut dire que rien n'a changé.
  static void _checkFound(List<dynamic> rows) {
    if (rows.isEmpty) {
      throw const ApiException("Ce signalement n'existe plus.");
    }
  }

  /// Les photos sont privées : chacune reçoit une adresse temporaire.
  Future<List<FichesRetour>> _withPhotos(
    List<Map<String, dynamic>> rows,
  ) async {
    final paths = [
      for (final row in rows)
        if (row["photo_path"] case final String path) path,
    ];
    final urls = <String, String>{};
    if (paths.isNotEmpty) {
      try {
        final results = await _client.storage
            .from(photoBucket)
            .createSignedUrlsResult(paths, _photoLifetimeSeconds);
        for (final result in results) {
          if (result is SignedUrlSuccess) urls[result.path] = result.signedUrl;
        }
      } on StorageException {
        // Les signalements restent utiles sans leurs photos.
      }
    }
    return [
      for (final row in rows)
        FichesRetour.fromJson(row, photoUrl: urls[row["photo_path"]]),
    ];
  }

  static Future<T> _run<T>(Future<T> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } on ApiException {
      rethrow;
    } on PostgrestException catch (e) {
      throw ApiException("Le serveur a refusé la demande (${e.code}).");
    } on AuthException {
      throw const ApiException("Votre session a expiré : reconnectez-vous.");
    } on Exception {
      throw const ApiException(
        "Impossible de joindre le serveur. Vérifiez votre connexion.",
      );
    }
  }
}
