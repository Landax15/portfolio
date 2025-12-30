import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherWidget extends StatefulWidget {
  const WeatherWidget({super.key});

  @override
  State<WeatherWidget> createState() => _WeatherWidgetState();
}

class _WeatherWidgetState extends State<WeatherWidget> {
  String city = "Tunis";
  double? temp;
  String? description;
  bool isLoading = true;
  String? errorMessage;

  final String apiKey = "f2fa1576adfc5b7cf5d6080d1f8cb7b3"; // Code api

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final url =
        "https://api.openweathermap.org/data/2.5/weather?q=$city&appid=$apiKey&units=metric";

    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
      debugPrint('Weather response status: ${response.statusCode}');
      debugPrint('Weather response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          temp = (data["main"]?["temp"] as num?)?.toDouble();
          description = data["weather"]?[0]?["main"]?.toString();
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "Server error: ${response.statusCode}";
        });
      }
    } catch (e) {
      debugPrint('Weather fetch error: $e');
      setState(() {
        isLoading = false;
        errorMessage = "Network/Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // If network always unreliable and you want a fixed default temp:
    // final displayTemp = temp ?? 24.0; // uncomment to force default value

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: isLoading
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text("Loading...", style: TextStyle(fontSize: 16)),
              ],
            )
          : errorMessage != null
              ? Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.redAccent),
                        const SizedBox(width: 8),
                        Flexible(child: Text(errorMessage!, style: const TextStyle(fontSize: 14))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: fetchWeather,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Retry"),
                    ),
                    const SizedBox(height: 8),
                    // Optional: show a fallback temperature from local asset or default
                    Text("Temp: -- °C", style: const TextStyle(fontSize: 16)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "$city - ${temp != null ? "${temp!.toStringAsFixed(1)}°C" : "N/A"}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(description ?? "", style: const TextStyle(fontSize: 15)),
                  ],
                ),
    );
  }
}