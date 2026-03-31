import 'package:latlong2/latlong.dart';

class Fair {
  final String name;
  final LatLng location;
  final int points;
  final double radius;

  Fair({
    required this.name,
    required this.location,
    required this.points,
    this.radius = 500,
  });
}
