import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/fair_model.dart';

class AppConstants {
  // Branding Colors
  static const Color primaryBlue = Color(0xFF2196F3);
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color errorRed = Color(0xFFF44336);
  static const Color backgroundWhite = Colors.white;

  static const String mapUrl =
      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png';
  static const List<String> mapSubdomains = ['a', 'b', 'c', 'd'];
  static const String userAgent = 'com.southern.university.fair_checkin';

  static final List<Fair> allFairs = [
    Fair(
      name: "Southern UC Education Fair",
      location: const LatLng(1.5336, 103.6819),
      points: 50,
      radius: 1000.0,
    ),
    Fair(
      name: "UTM Career Expo",
      location: const LatLng(1.5585, 103.6378),
      points: 50,
      radius: 1000.0,
    ),
    Fair(
      name: "JB Sentral Career Expo",
      location: const LatLng(1.4799, 103.7643),
      points: 50,
      radius: 1000.0,
    ),
  ];

  static const double initialZoom = 15.0;
  static const double minZoom = 3.0;
  static const double maxZoom = 18.0;
}
