import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class Utils {
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static void showSnackBar(String? text, {Color color = Colors.red}) {
    if (text == null) return;
    messengerKey.currentState
      ?..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  /// Icône par catégorie. Les clés sont les noms enregistrés en base.
  static const animalIcons = {
    "Oiseau": FontAwesomeIcons.crow,
    "Reptile": FontAwesomeIcons.dragon,
    "Mouton": FontAwesomeIcons.hippo,
    "Cheval": FontAwesomeIcons.horse,
    "Chien": FontAwesomeIcons.dog,
    "Chat": FontAwesomeIcons.cat,
    "Autre": FontAwesomeIcons.question,
  };

  static Widget animalIcon(String category, {Color? color, double? size}) =>
      FaIcon(
        animalIcons[category] ?? FontAwesomeIcons.mapPin,
        color: color,
        size: size,
      );

  /// Les clés sont les états enregistrés en base.
  static const _statusColors = {
    "Blessé": Colors.amber,
    "Errant": Colors.blue,
    "Maltraité": Colors.red,
    "Mort": Colors.black,
  };

  static Color statusColor(String status) =>
      _statusColors[status] ?? Colors.grey;
}
