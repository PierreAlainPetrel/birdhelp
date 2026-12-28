import 'package:birdhelp/fiche_form_page.dart';
import 'package:birdhelp/models/fiche_retour.dart';
import 'package:birdhelp/models/helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

const _helper = Helper(firstName: "Alex", email: "alex@test.fr");

FakeApi _api() => FakeApi({
  "/categories": (_) => [
    {"id": 5, "name": "Chien"},
    {"id": 6, "name": "Chat"},
  ],
  "/healthstatus": (_) => [
    {"id": 2, "status": "animal érrant"},
  ],
  "/user/fiche/update/1": (_) => null,
});

void main() {
  testWidgets("liste les champs manquants sans rien envoyer", (tester) async {
    final api = _api();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FicheFormPage(helper: _helper, service: api.service),
        ),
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
                  helper: _helper,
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

    final (path, body) = api.requests.last;
    expect(path, "/user/fiche/update/1");
    expect(body!["color"], "blanc");
    expect(body["Animal"], 5);
    expect(body["healthstatus"], 2);
    expect(body["geographicCoordinate"], [2.35, 48.0]);
    expect(body["photo"], isNull);
    expect(find.text("ouvrir"), findsOneWidget);
  });
}
