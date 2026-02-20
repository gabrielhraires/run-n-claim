import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class Territory {
  final String id;
  final String ownerId;
  final List<LatLng> points;
  final Color color;
  final String label;

  Territory({
    required this.id,
    required this.ownerId,
    required this.points,
    required this.color,
    required this.label,
  });

  // Simple logic to calculate area roughly or just perimeter length as points
  double calculateScore() {
    // very rough estimation, could be improved with proper geo-math
    return points.length * 10.0; 
  }
  LatLng getCenter() {
    if (points.isEmpty) return const LatLng(0, 0);

    double sumLat = 0;
    double sumLng = 0;

    for (var point in points) {
      sumLat += point.latitude;
      sumLng += point.longitude;
    }

    return LatLng(sumLat / points.length, sumLng / points.length);
  }
}
