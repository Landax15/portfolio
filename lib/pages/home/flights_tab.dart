import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../core/languages.dart';
import 'package:intl/intl.dart';

import '../../models/flight_model.dart';
import '../../core/services/flight_service.dart';

import 'flights/booking_page.dart';

class FlightsPage extends StatefulWidget {
  const FlightsPage({super.key});

  @override
  State<FlightsPage> createState() => _FlightsPageState();
}

class _FlightsPageState extends State<FlightsPage>
    with TickerProviderStateMixin {
  late AnimationController _planeController;
  late AnimationController _cloudController;
  late Animation<double> _planeBob;

  final List<String> cities = [
    "Tunis",
    "Paris",
    "Tokyo",
    "Dubai",
    "Istanbul",
    "Rome",
    "New York"
  ];

  String? _fromCity = "Tunis";
  String? _toCity = "Paris";
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _searchText = "";

  @override
  void initState() {
    super.initState();
    _planeController =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat();
    _cloudController =
        AnimationController(vsync: this, duration: const Duration(seconds: 30))
          ..repeat();
    _planeBob = Tween(begin: -6.0, end: 6.0).animate(CurvedAnimation(
        parent: _planeController, curve: Curves.easeInOut));

    _selectedDate = DateTime.now().add(const Duration(days: 3));
    _selectedTime = const TimeOfDay(hour: 10, minute: 30);
  }

  @override
  void dispose() {
    _planeController.dispose();
    _cloudController.dispose();
    super.dispose();
  }

  List<FlightModel> get filteredFlights {
    final raw = FlightService.search(from: _fromCity, to: _toCity);
    final q = _searchText.trim().toLowerCase();
    if (q.isEmpty) return raw;
    return raw
        .where((f) =>
            f.to.toLowerCase().contains(q) ||
            f.from.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final res = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (res != null) setState(() => _selectedDate = res);
  }

  Future<void> _pickTime() async {
    final res = await showTimePicker(
        context: context,
        initialTime:
            _selectedTime ?? const TimeOfDay(hour: 10, minute: 30));
    if (res != null) setState(() => _selectedTime = res);
  }

  void _goToBooking(FlightModel f) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingPage(
          flight: f,
          date: _selectedDate ?? DateTime.now(),
          time: _selectedTime ??
              const TimeOfDay(hour: 10, minute: 30),
          walletBalance: 0, // wallet 
          onWalletUsed: (_) {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final langProv = Provider.of<LanguageProvider>(context);
    final tLocal = (String key) => AppLanguage.t(langProv.language, key);

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor =
        isDark ? const Color(0xFF0D1B2A) : const Color(0xFFB3E5FC);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(tLocal("flightsPage") ?? "Flights"),
        backgroundColor: isDark ? const Color(0xFF1B263B) : Colors.blueAccent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _cloudController,
            builder: (context, child) {
              return CustomPaint(
                  painter: _CloudPainter(_cloudController.value, isDark),
                  child: Container());
            },
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search Bar
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                                color: Colors.black12,
                                blurRadius: 8,
                                offset: Offset(0, 3))
                          ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          onChanged: (v) =>
                              setState(() => _searchText = v),
                          decoration: InputDecoration(
                              hintText: "Search destination...",
                              border: InputBorder.none),
                        ),
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // From + To + Date + Time card
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                                child: _buildCityDropdown(
                                    "From", _fromCity,
                                    (v) => setState(() => _fromCity = v))),
                            const SizedBox(width: 8),
                            const Icon(Icons.swap_horiz,
                                color: Colors.blueAccent),
                            const SizedBox(width: 8),
                            Expanded(
                                child: _buildCityDropdown(
                                    "To", _toCity,
                                    (v) => setState(() => _toCity = v))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                  onTap: _pickDate,
                                  child: _pickerBox(
                                      Icons.calendar_today,
                                      _selectedDate == null
                                          ? "Pick date"
                                          : DateFormat.yMMMd(
                                                  langProv.language)
                                              .format(_selectedDate!))),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: GestureDetector(
                                  onTap: _pickTime,
                                  child: _pickerBox(
                                      Icons.access_time,
                                      _selectedTime == null
                                          ? "Pick time"
                                          : _selectedTime!
                                              .format(context))),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Results count + reset
                Row(
                  children: [
                    Text(
                        "${filteredFlights.length} ${tLocal("results") ?? "results"}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _fromCity = "Tunis";
                          _toCity = "Paris";
                          _selectedDate =
                              DateTime.now().add(const Duration(days: 3));
                          _selectedTime =
                              const TimeOfDay(hour: 10, minute: 30);
                          _searchText = "";
                        });
                      },
                      icon: const Icon(Icons.refresh, size: 18),
                      label: Text(tLocal("reset") ?? "reset"),
                    )
                  ],
                ),

                const SizedBox(height: 6),

                Expanded(
                  child: filteredFlights.isEmpty
                      ? const Center(
                          child: Text("No flights found"),
                        )
                      : ListView.builder(
                          itemCount: filteredFlights.length,
                          itemBuilder: (ctx, i) {
                            final f = filteredFlights[i];
                            return AnimatedBuilder(
                              animation: _planeBob,
                              builder: (_, child) {
                                return Transform.translate(
                                  offset: Offset(
                                      0, math.sin(_planeBob.value) * 4),
                                  child: child,
                                );
                              },
                              child: Card(
                                elevation: 6,
                                margin:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                          backgroundColor: Colors.blueAccent,
                                          child: const Icon(
                                              Icons.flight_takeoff,
                                              color: Colors.white)),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                                "${f.from} → ${f.to}",
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            const SizedBox(height: 4),
                                            Text(
                                                "departure: ${f.time} • ${f.duration}",
                                                style: TextStyle(
                                                    color: Colors.grey[700])),
                                            const SizedBox(height: 4),
                                            Text(
                                                "Date: ${DateFormat.yMMMd(langProv.language).format(_selectedDate!)}",
                                                style: TextStyle(
                                                    color: Colors.grey[700])),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                              "${f.price.toStringAsFixed(0)}${f.currency}",
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                  color: Colors.blueAccent)),
                                          const SizedBox(height: 6),
                                          SizedBox(
                                            height: 32,
                                            child: ElevatedButton(
                                              onPressed: () =>
                                                  _goToBooking(f),
                                              style:
                                                  ElevatedButton.styleFrom(
                                                      padding: const EdgeInsets
                                                              .symmetric(
                                                          horizontal: 12),
                                                      shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                  10))),
                                              child: const Text("Book",
                                                  style: TextStyle(
                                                      fontSize: 12)),
                                            ),
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pickerBox(IconData icon, String text) {
    return Container(
      padding:
          const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.blue[50]),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildCityDropdown(
      String label, String? value, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: value,
          items: cities
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 8),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10))),
        )
      ],
    );
  }
}

class _CloudPainter extends CustomPainter {
  final double t;
  final bool isDark;
  _CloudPainter(this.t, this.isDark);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = (isDark ? Colors.white12 : Colors.white).withOpacity(0.9);

    for (int i = 0; i < 4; i++) {
      final double baseX =
          ((t * (i + 1) * 200) % (size.width + 300)) - 150;
      final double y = 60 + i * 40;
      _drawCloud(canvas, Offset(baseX, y), paint, scale: 1 - i * 0.12);
    }
  }

  void _drawCloud(Canvas canvas, Offset o, Paint paint,
      {double scale = 1}) {
    final Path p = Path()
      ..addOval(Rect.fromCircle(center: o, radius: 24 * scale))
      ..addOval(Rect.fromCircle(
          center: o + Offset(30 * scale, 10 * scale),
          radius: 18 * scale))
      ..addOval(Rect.fromCircle(
          center: o + Offset(-30 * scale, 10 * scale),
          radius: 18 * scale))
      ..addOval(Rect.fromCircle(
          center: o + Offset(0, 18 * scale), radius: 26 * scale));
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant _CloudPainter oldDelegate) => true;
}
