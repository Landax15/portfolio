// lib/pages/home/flights/booking_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/flight_model.dart';
import '../../payment/payment_page.dart';
import 'package:provider/provider.dart';
import '../../../providers/language_provider.dart';

class BookingPage extends StatefulWidget {
  final FlightModel flight;
  final DateTime date;
  final TimeOfDay time;
  final double walletBalance;
  final Function(double) onWalletUsed;

  const BookingPage({
    Key? key,
    required this.flight,
    required this.date,
    required this.time,
    required this.walletBalance,
    required this.onWalletUsed,
  }) : super(key: key);

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  int pax = 1;

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context).language;
    final dateStr = DateFormat.yMMMMd(lang).format(widget.date);
    final timeStr = widget.time.format(context);

    final total = widget.flight.price * pax;

    return Scaffold(
      appBar: AppBar(title: const Text("Review & Payment"), elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("${widget.flight.from} → ${widget.flight.to}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("$dateStr • $timeStr • ${widget.flight.duration}"),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Text("Passengers", style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 12),
                    IconButton(onPressed: () => setState(() => pax = (pax > 1) ? pax - 1 : 1), icon: const Icon(Icons.remove_circle_outline)),
                    Text("$pax", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    IconButton(onPressed: () => setState(() => pax++), icon: const Icon(Icons.add_circle_outline)),
                    const Spacer(),
                    Text("${total.toStringAsFixed(0)}${widget.flight.currency}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ]),
                ]),
              ),
            ),

            const SizedBox(height: 16),

            ListTile(
              leading: const Icon(Icons.account_balance_wallet),
              title: const Text("Wallet balance"),
              subtitle: Text("${widget.walletBalance.toStringAsFixed(0)}€"),
              trailing: ElevatedButton(
                onPressed: widget.walletBalance >= total
                    ? () async {
                        // use wallet -> complete quickly
                        widget.onWalletUsed(total);
                        Navigator.pop(context, true); // indicate success
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Paid with wallet (mock)")));
                      }
                    : null,
                child: const Text("Use wallet"),
              ),
            ),

            const SizedBox(height: 8),

            Expanded(child: Container()),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentPage(
                            flight: widget.flight,
                            date: widget.date,
                            time: widget.time,
                            pax: pax,
                          ),
                        ),
                      );
                    },
                    child: const Text("Proceed to Payment"),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
