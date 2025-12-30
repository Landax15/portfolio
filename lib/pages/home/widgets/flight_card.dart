import 'package:flutter/material.dart';

class FlightCard extends StatelessWidget {
  final String flightNumber;
  final String destination;
  final String departureTime;
  final String status;

  const FlightCard({
    super.key,
    required this.flightNumber,
    required this.destination,
    required this.departureTime,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              flightNumber,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent),
            ),
            const SizedBox(height: 5),
            Text(destination,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Départ: $departureTime",
                    style: const TextStyle(color: Colors.black54)),
                Text(
                  status,
                  style: TextStyle(
                      color: status == "Delayed"
                          ? Colors.redAccent
                          : Colors.green,
                      fontWeight: FontWeight.bold),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
