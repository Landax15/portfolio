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
  String description = "";
  double temperature = 0.0;
  String icon = "";

  Future<void> fetchWeather() async {
    const apiKey = "YOUR_API_KEY_HNA";
    final url = Uri.parse(
        "https://api.openweathermap.org/data/2.5/weather?q=Tunis&appid=$apiKey&units=metric");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          temperature = data["main"]["temp"];
          description = data["weather"][0]["description"];
          icon = data["weather"][0]["icon"];
        });
      } else {
        debugPrint("Weather API error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching weather: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon.isNotEmpty)
              Image.network(
                "https://openweathermap.org/img/wn/$icon@2x.png",
                width: 50,
              ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$city - ${temperature.toStringAsFixed(1)}°C",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  description.isNotEmpty
                      ? description[0].toUpperCase() + description.substring(1)
                      : "Loading...",
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
