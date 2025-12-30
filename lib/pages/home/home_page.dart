import 'package:airlink_app/core/languages.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/weather_widget.dart';
import 'dart:math' as math;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _planeController;

  String t(BuildContext context, String key) {
    final lang = Provider.of<LanguageProvider>(context).language;
    return AppLanguage.t(lang, key);
  }

  @override
  void initState() {
    super.initState();
    _planeController =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat();
  }

  @override
  void dispose() {
    _planeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final bgGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? const [Color(0xFF0D1B2A), Color(0xFF1B263B)]
          : const [Color(0xFF87CEEB), Colors.white],
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(gradient: bgGradient),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: isDark ? StarPainter() : CloudPainter(),
              ),
            ),

            // ✈️ Plane Animation
            AnimatedBuilder(
              animation: _planeController,
              builder: (context, child) {
                final width = MediaQuery.of(context).size.width;
                final posX = _planeController.value * width * 1.2 - 100;
                final posY =
                    150 + 20 * math.sin(_planeController.value * 2 * math.pi);

                return Positioned(
                  left: posX,
                  top: posY,
                  child: Transform.rotate(
                    angle: -0.05 * math.pi,
                    child: Icon(
                      Icons.flight_takeoff_rounded,
                      size: 60,
                      color: isDark ? Colors.white : Colors.blueAccent,
                    ),
                  ),
                );
              },
            ),

            // 🌤️ Content
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t(context, "welcome"),
                      style: GoogleFonts.poppins(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t(context, "flight_info"),
                      style: GoogleFonts.poppins(
                        color: isDark ? Colors.white70 : Colors.grey.shade800,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 20),
                    const WeatherWidget(),
                    const SizedBox(height: 40),

                    // Destinations
                    Text(
                      t(context, "popular_destinations"),
                      style: GoogleFonts.poppins(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 15),

                    SizedBox(
                      height: 160,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: _buildDestinations(context),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Services
                    Text(
                      t(context, "our_services"),
                      style: GoogleFonts.poppins(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 15),

                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 1.3,
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                      children: _buildServices(context, isDark),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🏙️ Destinations UI (use local assets images)
  List<Widget> _buildDestinations(BuildContext context) {
    final cities = [
      {"name": "Paris", "asset": "assets/images/paris.png"},
      {"name": "Dubai", "asset": "assets/images/dubai.png"},
      {"name": "Tokyo", "asset": "assets/images/tokyo.png"},
      {"name": "New York", "asset": "assets/images/newyork.png"},
    ];

    return cities.map((c) {
      return Container(
        width: 140,
        margin: const EdgeInsets.only(right: 15),
        child: Material(
          color: Colors.transparent,
          elevation: 6,
          borderRadius: BorderRadius.circular(15),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Use Asset image (local)
                Image.asset(
                  c["asset"]!,
                  fit: BoxFit.cover,
                ),

                // gradient overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black.withOpacity(0.45), Colors.transparent],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),

                // city label
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      c["name"]!,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  // ⚙️ Services
  List<Widget> _buildServices(BuildContext context, bool isDark) {
    final lang = Provider.of<LanguageProvider>(context).language;

    final services = [
      {"icon": Icons.flight, "label": AppLanguage.t(lang, "book_flights")},
      {"icon": Icons.hotel, "label": AppLanguage.t(lang, "find_hotels")},
      {"icon": Icons.local_taxi, "label": AppLanguage.t(lang, "taxi_service")},
      {"icon": Icons.support_agent, "label": AppLanguage.t(lang, "support")},
    ];

    return services.map((s) {
      return Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: const Offset(0, 3),
              )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              s["icon"] as IconData,
              size: 40,
              color: isDark ? Colors.white : Colors.blueAccent,
            ),
            const SizedBox(height: 8),
            Text(
              s["label"].toString(),
              style: GoogleFonts.poppins(
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}

// ☁️ Cloud Painter
class CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.8);

    canvas.drawCircle(const Offset(100, 150), 40, paint);
    canvas.drawCircle(const Offset(130, 140), 50, paint);
    canvas.drawCircle(const Offset(170, 150), 40, paint);

    canvas.drawCircle(Offset(size.width - 100, 200), 50, paint);
    canvas.drawCircle(Offset(size.width - 130, 190), 40, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// ⭐ Stars Painter
class StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.8);
    final rnd = math.Random();

    for (int i = 0; i < 100; i++) {
      double x = rnd.nextDouble() * size.width;
      double y = rnd.nextDouble() * size.height * 0.6;

      canvas.drawCircle(Offset(x, y), rnd.nextDouble() * 2, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}