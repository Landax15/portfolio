// lib/services/flight_service.dart
import 'package:airlink_app/models/flight_model.dart';

class FlightService {
  // mock DB for now
  static List<FlightModel> allFlights = [
    FlightModel(from: "Tunis", to: "Paris", time: "10:30", duration: "3h 10m", price: 450.0, currency: "€"),
    FlightModel(from: "Tunis", to: "Tokyo", time: "01:00", duration: "12h 40m", price: 980.0, currency: "€"),
    FlightModel(from: "Tunis", to: "Dubai", time: "14:00", duration: "4h 0m", price: 600.0, currency: "€"),
    FlightModel(from: "Tunis", to: "Rome", time: "18:45", duration: "1h 50m", price: 320.0, currency: "€"),
    FlightModel(from: "Tunis", to: "Istanbul", time: "09:15", duration: "3h 30m", price: 500.0, currency: "€"),
    FlightModel(from: "Tunis", to: "New York", time: "22:10", duration: "9h 10m", price: 1200.0, currency: "€"),
  ];

  // filter flights based on criteria (simulate DB/query)
  static List<FlightModel> search({String? from, String? to}) {
    return allFlights.where((f) {
      if (from != null && from.isNotEmpty && f.from != from) return false;
      if (to != null && to.isNotEmpty && f.to != to) return false;
      return true;
    }).toList();
  }
}
