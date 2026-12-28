import 'package:birdhelp/models/fiche.dart';
import 'package:birdhelp/models/fiche_retour.dart';
import 'package:birdhelp/services/remote_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'fakes.dart';

const _fiche = Fiche(
  id: 1,
  categoryId: 5,
  healthStatusId: 2,
  position: LatLng(48, 2.35),
  color: "noir",
  description: "Près du port",
  photoPath: "moi/2.jpg",
);

void main() {
  test("recherche par rayon : position, puis adresse des photos", () async {
    final api = FakeApi({
      "POST /rest/v1/rpc/reports_within": (_) => [
        nearbyJson(photo: "moi/1.jpg"),
        nearbyJson(id: 2, photo: "moi/perdue.jpg"),
        nearbyJson(id: 3),
      ],
      "POST /storage/v1/object/sign/animals": (_) => [
        {"path": "moi/1.jpg", "signedURL": "/object/sign/1", "error": null},
        {"path": "moi/perdue.jpg", "signedURL": null, "error": "absente"},
      ],
    });
    final fiches = await api.service.getFicheRetourByRadius(
      const LatLng(48, 2),
      5000,
    );
    expect(api.requests.first.body, {
      "latitude": 48.0,
      "longitude": 2.0,
      "radius_m": 5000.0,
    });
    expect(api.requests.last.body["paths"], ["moi/1.jpg", "moi/perdue.jpg"]);
    expect(fiches.first.position, const LatLng(48, 2.35));
    expect(fiches.first.photoUrl, contains("/object/sign/1"));
    expect(fiches[1].photoUrl, isNull);
    expect(fiches[2].photoUrl, isNull);
  });

  test("photos indisponibles : les signalements restent affichés", () async {
    final api = FakeApi({
      "GET /rest/v1/report_details": (_) => [ficheJson(photo: "moi/1.jpg")],
    });
    final fiches = await api.service.getMyFiches();
    expect(fiches.single.photoUrl, isNull);
    expect(api.requests.first.url.queryParameters["author_id"], "eq.moi");
  });

  test("modifier avec une nouvelle photo efface l'ancienne", () async {
    final api = FakeApi({
      "PATCH /rest/v1/reports": (_) => [
        {"id": 1},
      ],
      "DELETE /storage/v1/object/animals": (_) => [],
    });
    await api.service.updateFiche(_fiche, oldPhotoPath: "moi/1.jpg");
    expect(api.requests.first.url.queryParameters["id"], "eq.1");
    expect(api.requests.last.body, {
      "prefixes": ["moi/1.jpg"],
    });
  });

  test("rien de supprimé : l'échec est signalé, la photo gardée", () async {
    final api = FakeApi({"DELETE /rest/v1/reports": (_) => []});
    final fiche = FichesRetour.fromJson(ficheJson(photo: "moi/1.jpg"));
    await expectLater(
      api.service.deleteFiche(fiche),
      throwsA(isA<ApiException>()),
    );
    expect(api.requests, hasLength(1));
  });

  test("signale un refus du serveur au lieu de le masquer", () {
    final api = FakeApi({
      "POST /rest/v1/reports": (_) => {"code": "42501", "message": "refus"},
    })..status = 403;
    expect(
      api.service.postFiche(_fiche),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          "message",
          contains("42501"),
        ),
      ),
    );
  });
}
