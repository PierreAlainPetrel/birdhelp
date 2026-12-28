import 'package:birdhelp/services/remote_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'fakes.dart';

void main() {
  test("lit une fiche, même avec une latitude entière et sans photo", () async {
    final api = FakeApi({
      "/coordinates/by_current_position/radius": (_) => [ficheJson()],
    });
    final fiches = await api.service.getFicheRetourByRadius(
      const LatLng(48, 2),
      5000,
    );
    expect(fiches.single.position, const LatLng(48, 2.35));
    expect(fiches.single.photo, isNull);
    expect(fiches.single.healthStatus, "animal érrant");
    expect(api.requests.single.$2, {
      "coordinates": {"latitude": 48.0, "longitude": 2.0},
      "radius": 5000.0,
    });
  });

  test("encode l'email dans l'adresse", () async {
    final api = FakeApi({"/user/fiche/count/a%2Fb%40test.fr": (_) => 3});
    expect(await api.service.countFiche("a/b@test.fr"), 3);
  });

  test("signale un refus du serveur au lieu de le masquer", () {
    final api = FakeApi({"/user/delete/fiche/1": (_) => null})..status = 403;
    expect(
      api.service.deleteFicheById(1, "a@test.fr"),
      throwsA(isA<ApiException>()),
    );
  });
}
