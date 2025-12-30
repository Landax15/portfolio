// lib/pages/home/flights/payment_success_page.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PaymentSuccessPage extends StatelessWidget {
  final String from;
  final String to;
  final DateTime date;
  final String time;
  final int pax;
  final double amount;

  const PaymentSuccessPage({
    super.key,
    required this.from,
    required this.to,
    required this.date,
    required this.time,
    required this.pax,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat.yMMMMd().format(date);

    return Scaffold(
      appBar: AppBar(title: const Text("Payment Success")),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(22.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, size: 110, color: Colors.green),
                const SizedBox(height: 18),

                const Text(
                  "Payment Successful",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                Text("From: $from", style: const TextStyle(fontSize: 16)),
                Text("To: $to", style: const TextStyle(fontSize: 16)),
                Text("Date: $dateStr", style: const TextStyle(fontSize: 16)),
                Text("Time: $time", style: const TextStyle(fontSize: 16)),
                Text("Passengers: $pax", style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 10),

                Text(
                  "Total Paid: ${amount.toStringAsFixed(0)}€",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                ),

                const SizedBox(height: 26),

                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text("Back to Home"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
