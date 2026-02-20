import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:turf_war/controllers/game_controller.dart';
import 'package:turf_war/controllers/language_controller.dart';
import 'package:turf_war/l10n/app_localizations.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final MapController _mapController = MapController();
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
      setState(() {
        _permissionGranted = true;
      });
      // Start the background service to fetch location even if not recording yet
      final service = FlutterBackgroundService();
      if (!(await service.isRunning())) {
        service.startService();
      }
    }
  }

  // No manual stream subscription needed here anymore


  bool _hasAutoCentered = false;

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameController>(context);

    // Auto-center map on first valid location
    if (!_hasAutoCentered && gameState.lastKnownPosition != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_hasAutoCentered) { // Double check
          try {
            _mapController.move(gameState.lastKnownPosition!, 15.0);
            setState(() {
              _hasAutoCentered = true;
            });
          } catch (e) {
            // Map not ready
          }
        }
      });
    }

    return Scaffold(
      body: Stack(
        children: [
          _permissionGranted 
            ? FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: const LatLng(-23.5505, -46.6333), // Default to SP/Brazil or user loc
                  initialZoom: 15.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.antigravity.turf_war',
                    // tileProvider: NetworkTileProvider(), // Default
                  ),
                  // Draw Territories
                  // Draw Territories
                  PolygonLayer(
                    polygons: gameState.territories.map((t) => Polygon(
                      points: t.points,
                      color: t.color,
                      borderStrokeWidth: 2,
                      borderColor: t.color.withOpacity(1),
                      isFilled: true,
                    )).toList(),
                  ),
                  // Territory Labels (Owner Avatar)
                  MarkerLayer(
                    markers: gameState.territories.map((t) {
                      final center = t.getCenter();
                      return Marker(
                        point: center,
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        child: Transform.translate(
                          offset: const Offset(-10, -15),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                              image: const DecorationImage(
                                image: AssetImage('assets/images/profile.jpg'),
                                fit: BoxFit.cover,
                              ),
                              boxShadow: const [
                                 BoxShadow(
                                   color: Colors.black45,
                                   blurRadius: 2,
                                   offset: Offset(0, 1),
                                 ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  // Draw Current Path
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: gameState.currentPath,
                        strokeWidth: 4.0,
                        color: gameState.currentPlayer.color,
                      ),
                    ],
                  ),
                  // Current Position Marker
                   if (gameState.lastKnownPosition != null)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: gameState.lastKnownPosition!,
                          width: 60,
                          height: 60,
                         child: Container(
                           decoration: BoxDecoration(
                             shape: BoxShape.circle,
                             border: Border.all(
                               color: gameState.currentPlayer.color,
                               width: 3.0,
                             ),
                             boxShadow: const [
                               BoxShadow(
                                 color: Colors.black54,
                                 blurRadius: 4,
                                 offset: Offset(0, 2),
                               ),
                             ],
                             image: const DecorationImage(
                               image: AssetImage('assets/images/profile.jpg'),
                               fit: BoxFit.cover,
                             ),
                           ),
                         ),
                        ),
                      ],
                    ),
                ],
              )
            : Center(child: Text(AppLocalizations.of(context).translate('waitingGps'))),
          
          // UI Overlays
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Card(
              color: Colors.black54,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("${AppLocalizations.of(context).translate('player')}: ${gameState.currentPlayer.name}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Text("${AppLocalizations.of(context).translate('score')}: ${gameState.currentPlayer.score}", style: const TextStyle(color: Colors.tealAccent, fontSize: 18)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.leaderboard, color: Colors.white),
                      onPressed: () {
                         // Show leaderboard
                         showModalBottomSheet(context: context, builder: (c) => _buildLeaderboard(c));
                      },
                    )
                  ],
                ),
              ),
            ),
          ),
          
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 30,
            right: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [

                // Center Location
                FloatingActionButton(
                  heroTag: "centerLoc",
                  onPressed: () {
                    if (gameState.lastKnownPosition != null) {
                       _mapController.move(gameState.lastKnownPosition!, 16.0);
                    } else {
                       ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(content: Text(AppLocalizations.of(context).translate('locationNotFound'))),
                       );
                    }
                  },
                  child: const Icon(Icons.my_location),
                ),
                const SizedBox(height: 16),
                // Main Action Button
                FloatingActionButton.extended(
                  heroTag: "recordBtn",
                  onPressed: () {
                    if (gameState.isRecording) {
                      gameState.stopRecording();
                    } else {
                      gameState.startRecording();
                    }
                  },
                  backgroundColor: gameState.isRecording ? Colors.red : Colors.green,
                  icon: Icon(gameState.isRecording ? Icons.stop : Icons.play_arrow),
                  label: Text(gameState.isRecording ? AppLocalizations.of(context).translate('stop') : AppLocalizations.of(context).translate('startRun')),
                ),
              ],
            ),
          ),
           Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 30,
            left: 20,
            child: FloatingActionButton(
              heroTag: "colorPicker",
              onPressed: () => _pickColor(context),
              backgroundColor: gameState.currentPlayer.color,
              child: const Icon(Icons.color_lens),
            ),
          ),
        ],
      ),
    );
  }

  void _pickColor(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).translate('pickColor')),
        content: Wrap(
          children: [Colors.red, Colors.blue, Colors.green, Colors.purple, Colors.orange, Colors.cyan].map((color) {
            return GestureDetector(
              onTap: () {
                 Provider.of<GameController>(context, listen: false).setPlayerColor(color);
                 Navigator.pop(context);
              },
              child: Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
  
  Widget _buildLeaderboard(BuildContext context) {
      return Container(
          height: 300,
          color: Colors.grey[900],
          padding: const EdgeInsets.all(20),
          child: Column(
              children: [
                  Text(AppLocalizations.of(context).translate('leaderboard'), style: const TextStyle(color: Colors.white, fontSize: 20)),
                  const SizedBox(height: 10),
                  // Mock list
                  ListTile(title: const Text("1. RunnerKing", style: TextStyle(color: Colors.white)), trailing: const Text("5000 pts", style: TextStyle(color: Colors.tealAccent))),
                  ListTile(title: Text("2. ${AppLocalizations.of(context).translate('you')}", style: const TextStyle(color: Colors.white)), trailing: Text("${Provider.of<GameController>(context, listen: false).currentPlayer.score} pts", style: const TextStyle(color: Colors.tealAccent))),
              ],
          ),
      );
  }
}
