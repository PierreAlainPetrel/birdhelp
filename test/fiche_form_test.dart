import 'package:birdhelp/fiche_form_page.dart';
import 'package:birdhelp/models/fiche_retour.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

FakeApi _api() => FakeApi({
  "GET /rest/v1/categories": (_) => [
    {"id": 5, "name": "Chien"},
    {"id": 6, "name": "Chat"},
  ],
  "GET /rest/v1/health_statuses": (_) => [
    {"id": 2, "name": "Errant"},
  ],
  "PATCH /rest/v1/reports": (_) => [
    {"id": 1},
  ],
});

void main() {
  testWidgets("liste les champs manquants sans rien envoyer", (tester) async {
    final api = _api();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: FicheFormPage(service: api.service)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text("Je signale"));
    await tester.tap(find.text("Je signale"));
    await tester.pumpAndSettle();
    expect(find.textContaining("la position, la catégorie"), findsOneWidget);
    expect(api.requests, hasLength(2));
  });

  testWidgets("modifie une fiche en gardant les valeurs non touchées", (
    tester,
  ) async {
    final api = _api();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<bool>(
                builder: (_) => FicheFormPage(
                  fiche: FichesRetour.fromJson(ficheJson()),
                  service: api.service,
                ),
              ),
            ),
            child: const Text("ouvrir"),
          ),
        ),
      ),
    );
    await tester.tap(find.text("ouvrir"));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, "blanc");
    await tester.ensureVisible(find.text("Enregistrer"));
    await tester.tap(find.text("Enregistrer"));
    await tester.pumpAndSettle();

    expect(api.requests.last.route, "PATCH /rest/v1/reports");
    // Pas de photo_path : la photo existante est conservée.
    expect(api.requests.last.body, {
      "category_id": 5,
      "health_status_id": 2,
      "location": "SRID=4326;POINT(2.35 48.0)",
      "color": "blanc",
      "description": "Près du port",
    });
    expect(find.text("ouvrir"), findsOneWidget);
  });
}
