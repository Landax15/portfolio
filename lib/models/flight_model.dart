// lib/models/flight_model.dart
class FlightModel {
  final String from;
  final String to;
  final String time;
  final String duration;
  final double price;
  final String currency;

  FlightModel({
    required this.from,
    required this.to,
    required this.time,
    required this.duration,
    required this.price,
    required this.currency,
  });

  factory FlightModel.fromMap(Map<String, dynamic> m) {
    return FlightModel(
      from: m['from'],
      to: m['to'],
      time: m['time'],
      duration: m['duration'],
      price: (m['price'] as num).toDouble(),
      currency: m['currency'] ?? '€',
    );
  }

  Map<String, dynamic> toMap() => {
        'from': from,
        'to': to,
        'time': time,
        'duration': duration,
        'price': price,
        'currency': currency,
      };
}
