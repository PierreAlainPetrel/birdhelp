import 'package:birdhelp/map_animal_around_page.dart';
import 'package:birdhelp/services/location_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

const _route = "/coordinates/by_current_position/radius";

Future<void> _open(
  WidgetTester tester,
  FakeApi api, {
  Future<LatLng> Function()? locate,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: MapAnimalAround(
          service: api.service,
          locate: locate ?? () async => const LatLng(48, 2.35),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets("sans résultat, la carte s'affiche quand même", (tester) async {
    await _open(tester, FakeApi({_route: (_) => []}));
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text("Aucun animal signalé à moins de 2 km"), findsOneWidget);
  });

  testWidgets("position refusée : message et nouvel essai", (tester) async {
    await _open(
      tester,
      FakeApi({}),
      locate: () async => throw const LocationException("Refusé"),
    );
    expect(find.text("Refusé"), findsOneWidget);
    expect(find.text("Réessayer"), findsOneWidget);
  });

  testWidgets("changer le rayon relance une seule recherche et remplace les "
      "résultats", (tester) async {
    final api = FakeApi({
      _route: (body) => body!["radius"] > 2000
          ? [ficheJson(), ficheJson(id: 2)]
          : [ficheJson()],
    });
    await _open(tester, api);
    expect(find.text("1 signalement(s) à moins de 2 km"), findsOneWidget);

    await tester.tap(find.byIcon(Icons.tune));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider), const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(api.requests, hasLength(2));
    expect(find.textContaining("2 signalement(s)"), findsOneWidget);

    // Retour au minimum : les animaux trop loin disparaissent.
    await tester.drag(find.byType(Slider), const Offset(-800, 0));
    await tester.pumpAndSettle();
    expect(find.text("1 signalement(s) à moins de 1 km"), findsOneWidget);
  });
}
