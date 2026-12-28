import 'package:birdhelp/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Importer main.dart force la compilation de tous les écrans.
  test("l'application se compile", () => expect(const MyApp(), isNotNull));
}
