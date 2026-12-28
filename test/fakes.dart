import 'dart:convert';

import 'package:birdhelp/services/remote_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Ligne au format exact renvoyé par `report_details`.
Map<String, dynamic> ficheJson({int id = 1, String? photo}) => {
  "id": id,
  "author_id": "moi",
  "author_name": "Alex",
  "category_id": 5,
  "category": "Chien",
  "health_status_id": 2,
  "health_status": "Errant",
  "latitude": 48,
  "longitude": 2.35,
  "color": "noir",
  "description": "Près du port",
  "photo_path": photo,
  "created_at": "2026-08-30T11:25:45.123+00:00",
};

/// La même, au format renvoyé par `reports_within`.
Map<String, dynamic> nearbyJson({int id = 1, String? photo}) {
  final json = ficheJson(id: id, photo: photo);
  json["report_latitude"] = json.remove("latitude");
  json["report_longitude"] = json.remove("longitude");
  return json;
}

/// Service branché sur de fausses réponses, qui note les requêtes reçues.
/// Les routes s'écrivent « MÉTHODE /chemin ».
class FakeApi {
  FakeApi(this.routes);

  final Map<String, Object? Function(dynamic body)> routes;
  final requests = <({String route, Uri url, dynamic body})>[];
  int status = 200;

  late final service = RemoteService(
    userId: "moi",
    client: SupabaseClient(
      "http://api.test",
      "cle",
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        final body = request.body.isEmpty ? null : jsonDecode(request.body);
        final route = "${request.method} ${request.url.path}";
        requests.add((route: route, url: request.url, body: body));
        final answer = routes[route];
        return http.Response.bytes(
          utf8.encode(jsonEncode(answer == null ? {} : answer(body))),
          answer == null ? 404 : status,
          request: request,
          headers: {"content-type": "application/json"},
        );
      }),
    ),
  );
}
