import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../core/languages.dart';
import '../home/widgets/flight_tracker_map.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final TextEditingController _controller = TextEditingController();
  Map<String, dynamic>? flightData;
  bool isLoading = false;
  String? errorMessage;

  // API KEY
  final String apiKey = '3437e7a0c9fbf304cbd2c556fb2188d3';

  // 🔵 ترجمة
  String t(BuildContext context, String key) {
    final lang = Provider.of<LanguageProvider>(context).language;
    return AppLanguage.t(lang, key);
  }

  Future<void> fetchFlightData(String flightNumber) async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final url =
        'http://api.aviationstack.com/v1/flights?access_key=$apiKey&flight_iata=$flightNumber';

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['data'] != null && data['data'].isNotEmpty) {
          setState(() {
            flightData = data['data'][0];
          });
        } else {
          setState(() {
            errorMessage = "${t(context, 'no_flight')} $flightNumber";
          });
        }
      } else {
        setState(() {
          errorMessage = 'API error: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = '${t(context, "connection_error")}: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  double calculateProgress(String? depTime, String? arrTime) {
    if (depTime == null || arrTime == null) return 0;
    try {
      final departure = DateTime.parse(depTime);
      final arrival = DateTime.parse(arrTime);
      final now = DateTime.now().toUtc();
      final total = arrival.difference(departure).inMinutes;
      final passed = now.difference(departure).inMinutes;
      return (passed / total).clamp(0, 1).toDouble();
    } catch (_) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradient = const LinearGradient(
      colors: [Color(0xFF4B79A1), Color(0xFF283E51)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Container(
      decoration: BoxDecoration(gradient: gradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text('✈️ ${t(context, "flight_tracker")}'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: t(context, "enter_flight_number"),
                        hintStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: Colors.white10,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon:
                            const Icon(Icons.flight, color: Colors.white70),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () {
                      if (_controller.text.isNotEmpty) {
                        fetchFlightData(_controller.text.trim());
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                    ),
                    child: Text(t(context, "search")),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              if (isLoading)
                const CircularProgressIndicator(color: Colors.white),

              if (errorMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],

              if (flightData != null) buildFlightCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildFlightCard(BuildContext context) {
    final flight = flightData!;
    final dep = flight['departure'];
    final arr = flight['arrival'];
    final progress =
        calculateProgress(dep['estimated'], arr['estimated']) * 100;

    return Expanded(
      child: ListView(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔵 Flight Number
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      flight['flight']['iata'] ?? 'N/A',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        flight['flight_status'].toString().toUpperCase(),
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    const Icon(Icons.flight_takeoff, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(dep['airport'] ?? t(context, "unknown"))),
                    const Icon(Icons.flight_land, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(arr['airport'] ?? t(context, "unknown"))),
                  ],
                ),

                const SizedBox(height: 10),
                Text(t(context, "flight_progress")),
                const SizedBox(height: 5),

                LinearProgressIndicator(
                  value: progress / 100,
                  color: Colors.blueAccent,
                  backgroundColor: Colors.grey[300],
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(8),
                ),

                const SizedBox(height: 8),
                Text("${progress.toStringAsFixed(0)}%"),
              ],
            ),
          ),

          const FlightMap(),
        ],
      ),
    );
  }
}
