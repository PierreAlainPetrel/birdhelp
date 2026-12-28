import 'dart:convert';

import 'package:birdhelp/services/remote_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Fiche au format exact renvoyé par l'API.
Map<String, dynamic> ficheJson({int id = 1, String category = "Chien"}) => {
  "id": id,
  "helper": {"id": 1, "FirstName": "Alex", "LastName": "Non renseigner"},
  "animal": {"id": id, "color": "noir"},
  "healthStatus": "animal érrant",
  "category": category,
  "date": "2022-08-30 11:25:45",
  "photo": null,
  "description": "Près du port",
  "coordinates": {"id": id, "latitude": 48, "longitude": 2.35},
};

/// Service branché sur de fausses réponses, qui note les requêtes reçues.
class FakeApi {
  FakeApi(this.routes);

  final Map<String, Object? Function(Map<String, dynamic>? body)> routes;
  final requests = <(String path, Map<String, dynamic>? body)>[];
  int status = 200;

  late final service = RemoteService(
    baseUrl: "http://api.test",
    client: MockClient((request) async {
      final body = request.body.isEmpty
          ? null
          : jsonDecode(request.body) as Map<String, dynamic>;
      requests.add((request.url.path, body));
      final route = routes[request.url.path];
      if (route == null) return http.Response("", 404);
      return http.Response.bytes(utf8.encode(jsonEncode(route(body))), status);
    }),
  );
}
