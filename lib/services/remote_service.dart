import 'dart:convert';

import 'package:birdhelp/config.dart';
import 'package:birdhelp/models/categories.dart';
import 'package:birdhelp/models/fiche.dart';
import 'package:birdhelp/models/fiche_retour.dart';
import 'package:birdhelp/models/health_status.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Tous les appels à l'API passent par cette classe. Chaque méthode lève une
/// [ApiException] en cas d'échec : c'est à l'écran de l'afficher.
class RemoteService {
  RemoteService({http.Client? client, this._baseUrl = apiUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String _baseUrl;

  static const _timeout = Duration(seconds: 15);

  Future<List<Categories>> getCategories() async =>
      _list(await _get("/categories"), Categories.fromJson);

  Future<List<HealthStatus>> getStatus() async =>
      _list(await _get("/healthstatus"), HealthStatus.fromJson);

  Future<List<FichesRetour>> getAllFichesByUserMail(String mail) async => _list(
    await _get("/user/fiches/${Uri.encodeComponent(mail)}"),
    FichesRetour.fromJson,
  );

  Future<List<FichesRetour>> getFicheRetourByRadius(
    LatLng position,
    double radiusMeter,
  ) async => _list(
    await _post("/coordinates/by_current_position/radius", {
      "coordinates": {
        "latitude": position.latitude,
        "longitude": position.longitude,
      },
      "radius": radiusMeter,
    }),
    FichesRetour.fromJson,
  );

  Future<int> countFiche(String email) async =>
      await _get("/user/fiche/count/${Uri.encodeComponent(email)}") as int;

  Future<void> postFiche(Fiche fiche) => _post("/fiche", fiche.toJson());

  Future<void> updateFiche(Fiche fiche) =>
      _post("/user/fiche/update/${fiche.id}", fiche.toJson());

  Future<void> deleteFicheById(int id, String email) =>
      _post("/user/delete/fiche/$id", {"email": email});

  Future<dynamic> _get(String path) =>
      _send(() => _client.get(Uri.parse("$_baseUrl$path")));

  Future<dynamic> _post(String path, Map<String, dynamic> body) => _send(
    () => _client.post(
      Uri.parse("$_baseUrl$path"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    ),
  );

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on Exception {
      throw const ApiException(
        "Impossible de joindre le serveur. Vérifiez votre connexion.",
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        "Le serveur a refusé la demande (${response.statusCode}).",
      );
    }
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException("Réponse du serveur illisible.");
    }
  }

  static List<T> _list<T>(
    dynamic json,
    T Function(Map<String, dynamic>) fromJson,
  ) => [for (final item in json as List) fromJson(item)];
}
