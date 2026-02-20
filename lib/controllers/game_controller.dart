import 'dart:async';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';
import 'package:turf_war/models/player.dart';
import 'package:turf_war/models/territory.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

class GameController extends ChangeNotifier {
  Player currentPlayer = Player(
    id: const Uuid().v4(),
    name: "Runner 1",
    color: Colors.cyanAccent,
  );

  List<Territory> territories = [];
  List<LatLng> currentPath = [];
  bool isRecording = false;
  LatLng? lastKnownPosition;
  
  // Settings
  double closureThresholdMeters = 20.0;
  int minPointsForClosure = 5;

  // Mock "Online" Players
  List<Player> onlinePlayers = [];

  StreamSubscription? _serviceSubscription;

  GameController() {
    _initServiceListener();
  }

  void _initServiceListener() {
    FlutterBackgroundService().on('update').listen((data) {
      if (data != null) {
        final position = Position(
          latitude: (data['lat'] as num?)?.toDouble() ?? 0.0,
          longitude: (data['lng'] as num?)?.toDouble() ?? 0.0,
          timestamp: DateTime.now(),
          accuracy: 0.0,
          altitude: 0.0,
          heading: (data['heading'] as num?)?.toDouble() ?? 0.0,
          speed: (data['speed'] as num?)?.toDouble() ?? 0.0,
          speedAccuracy: 0.0,
          altitudeAccuracy: 0.0,
          headingAccuracy: 0.0,
        );
        updatePosition(position);
      }
    });
  }

  void startRecording() async {
    isRecording = true;
    currentPath.clear();
    
    final service = FlutterBackgroundService();
    var isRunning = await service.isRunning();
    if (!isRunning) {
      service.startService();
    }

    notifyListeners();
  }

  void stopRecording() {
    isRecording = false;
    currentPath.clear();
    
    // Optional: Stop service to save battery if not needed for anything else
    // FlutterBackgroundService().invoke("stopService"); 
    
    notifyListeners();
  }

  void updatePosition(Position position) {
    final newPoint = LatLng(position.latitude, position.longitude);
    lastKnownPosition = newPoint;
    notifyListeners();

    if (!isRecording) return;
    
    // Add point if moved enough to avoid jitter
    if (currentPath.isNotEmpty) {
      final Distance distance = const Distance();
      if (distance.as(LengthUnit.Meter, currentPath.last, newPoint) < 5) {
        return; 
      }
    }
    
    currentPath.add(newPoint);
    
    // Check for closure
    _checkClosure(newPoint);
  }

  void _checkClosure(LatLng currentPoint) {
    if (currentPath.length < minPointsForClosure) return;

    final startPoint = currentPath.first;
    final Distance distance = const Distance();
    
    // Check if we are back at start
    if (distance.as(LengthUnit.Meter, currentPoint, startPoint) < closureThresholdMeters) {
      // Loop closed!
      _createTerritory();
    }
  }

  void _createTerritory() {
    // Create polygon from current path
    final newTerritory = Territory(
      id: const Uuid().v4(),
      ownerId: currentPlayer.id,
      points: List.from(currentPath), // Copy list
      color: currentPlayer.color.withOpacity(0.4),
      label: currentPlayer.name,
    );

    // Logic to override existing territories if completely contained (simple bounding box check first)
    // For MVP, just add it. "Last one wins" overlapping logic handles visually by painter order
    // But strict logic: "capture inside" means existing ones are removed or shrunk.
    // We will just add on top for now.
    
    territories.add(newTerritory);
    currentPlayer.score += newTerritory.calculateScore().toInt();
    
    // Instead of stopping the recording, start a new path from the current position
    // This allows contiguous/adjacent territory drawing
    final LatLng endPoint = currentPath.isNotEmpty ? currentPath.last : (lastKnownPosition ?? LatLng(0,0));
    currentPath = [endPoint];
    // isRecording remains true
    
    notifyListeners();
  }

  void setPlayerColor(Color color) {
    currentPlayer.color = color;
    notifyListeners();
  }
}
