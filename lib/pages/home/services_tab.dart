import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math' as math;

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  _ServicePageState createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  bool _showFlight = false;
  double _progress = 0.0;

  late AnimationController _planeController;
  late AnimationController _bgAnim;
  late Animation<LatLng> _planeAnimation;
  late LatLng _planePos;

  final LatLng frankfurt = LatLng(50.1109, 8.6821);
  final LatLng newYork = LatLng(40.7128, -74.0060);

  @override
  void initState() {
    super.initState();

    _planePos = frankfurt;

    // 🎬 Plane animation
    _planeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );

    _planeAnimation = Tween<LatLng>(
      begin: frankfurt,
      end: newYork,
    ).animate(CurvedAnimation(
      parent: _planeController,
      curve: Curves.easeInOut,
    ));

    _planeController.addListener(() {
      setState(() {
        _planePos = _planeAnimation.value;
        _progress = _planeController.value;
      });
    });

    //  Background animated gradient
    _bgAnim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _planeController.dispose();
    _bgAnim.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _startFlight() {
    setState(() {
      _showFlight = true;
    });
    _planeController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🎨 Animated gradient background
          AnimatedBuilder(
            animation: _bgAnim,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.blue.shade300,
                      Colors.indigo.shade700.withOpacity(0.9),
                      Colors.purple.shade400
                    ],
                    transform: GradientRotation(_bgAnim.value * 2 * math.pi),
                  ),
                ),
              );
            },
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    "✈️ Flight Tracker",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Input
                  TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Enter flight code (e.g. LH400)',
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.9),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () {
                          if (_controller.text.trim().toUpperCase() == 'LH400') {
                            _startFlight();
                          }
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (_showFlight) ...[
                    // Flight Card
                    Card(
                      color: Colors.white.withOpacity(0.95),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 6,
                      child: ListTile(
                        leading: const Icon(Icons.flight_takeoff, color: Colors.blue),
                        title: const Text('Lufthansa LH400'),
                        subtitle: const Text('Frankfurt → New York'),
                        trailing: const Text(
                          'On Time',
                          style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Progress bar
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Flight Progress",
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Stack(
                          children: [
                            Container(
                              height: 10,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 400),
                              height: 10,
                              width: MediaQuery.of(context).size.width * 0.85 * _progress,
                              decoration: BoxDecoration(
                                color: Colors.blueAccent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            Positioned(
                              left: (MediaQuery.of(context).size.width * 0.85 * _progress) - 15,
                              top: -8,
                              child: const Icon(Icons.flight, color: Colors.white, size: 28),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "${(_progress * 100).toStringAsFixed(0)}% completed",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Map
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: _planePos,
                            initialZoom: 4.5,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                              subdomains: const ['a', 'b', 'c'],
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: _planePos,
                                  width: 60,
                                  height: 60,
                                  child: const Icon(
                                    Icons.airplanemode_active,
                                    color: Colors.red,
                                    size: 36,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
