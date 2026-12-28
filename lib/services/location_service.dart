import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';

class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Position actuelle. La permission n'est demandée qu'au moment où un écran en
/// a besoin, pour que l'application reste utilisable en cas de refus.
Future<LatLng> getCurrentPosition() async {
  final location = Location();

  if (!await location.serviceEnabled() && !await location.requestService()) {
    throw const LocationException("Activez la localisation du téléphone.");
  }

  var permission = await location.hasPermission();
  if (permission == PermissionStatus.denied) {
    permission = await location.requestPermission();
  }
  if (permission != PermissionStatus.granted &&
      permission != PermissionStatus.grantedLimited) {
    throw const LocationException(
      "Autorisez l'accès à la position dans les réglages du téléphone.",
    );
  }

  final data = await location.getLocation();
  final latitude = data.latitude, longitude = data.longitude;
  return LatLng(latitude, longitude);
}
