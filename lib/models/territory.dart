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

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (var point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    return LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2);
  }
}
