import 'dart:math' as math;
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _planeController;
  bool isNight = false;

  @override
  void initState() {
    super.initState();

    // background gradient animation controller
    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..repeat(reverse: true);

    // plane movement controller (loops)
    _planeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _planeController.dispose();
    super.dispose();
  }

  // helper for colors depending on mode
  Color _cardBg() => isNight ? const Color(0xFF0E1724) : Colors.white;
  Color _scaffoldBg() => isNight ? const Color(0xFF071026) : const Color(0xFFF0F6FF);
  Color _textColor() => isNight ? Colors.white : Colors.black87;
  Color _muted() => isNight ? Colors.white70 : Colors.black45;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: _scaffoldBg(),
      body: Stack(
        children: [
          // Animated gradient sky
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              // change gradient colors slightly with controller value
              final t = _bgController.value;
              final top = Color.lerp(
                  isNight ? const Color(0xFF011A2B) : const Color(0xFFB3E5FC),
                  isNight ? const Color(0xFF042136) : const Color(0xFF8EC5FF),
                  t)!;
              final bottom = Color.lerp(
                  isNight ? const Color(0xFF021017) : const Color(0xFFEBF8FF),
                  isNight ? const Color(0xFF0B2A3D) : const Color(0xFFBBDCF6),
                  (1 - t))!;

              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [top, bottom],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              );
            },
          ),

          // Stars for night
          if (isNight)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _StarPainter(progress: _bgController.value),
                ),
              ),
            ),

          // Clouds for day
          if (!isNight)
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _CloudPainter(progress: _bgController.value),
                ),
              ),
            ),

          // moving plane (follows a curve)
          AnimatedBuilder(
            animation: _planeController,
            builder: (context, child) {
              final t = _planeController.value; // 0..1
              // calculate a bezier path position across top area
              final start = Offset(-0.15 * w, 90);
              final control = Offset(w * 0.5, 20 - 40 * math.sin(t * 2 * math.pi));
              final end = Offset(w * 1.1, 120);
              final pos = _quadraticBezier(start, control, end, t);
              final angle = math.atan2(control.dy - pos.dy, control.dx - pos.dx);

              return Positioned(
                left: pos.dx,
                top: pos.dy,
                child: Transform.rotate(
                  angle: -angle * 0.2,
                  child: Opacity(
                    opacity: 0.95,
                    child: Icon(
                      Icons.flight,
                      size: 46,
                      color: isNight ? Colors.amberAccent : Colors.white,
                    ),
                  ),
                ),
              );
            },
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  // header row: back + title + mode toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: IconButton(
                          icon: Icon(Icons.arrow_back, color: _textColor()),
                          onPressed: () => Navigator.maybePop(context),
                        ),
                      ),
                      Text(
                        "Profile",
                        style: TextStyle(
                          color: _textColor(),
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // dark mode toggle
                      GestureDetector(
                        onTap: () => setState(() => isNight = !isNight),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _cardBg(),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isNight ? 0.5 : 0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              )
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(isNight ? Icons.nights_stay : Icons.wb_sunny,
                                  color: isNight ? Colors.yellowAccent : Colors.orange),
                              const SizedBox(width: 6),
                              Text(isNight ? "Night" : "Day",
                                  style: TextStyle(color: _textColor())),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // avatar + stats card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                    decoration: BoxDecoration(
                      color: _cardBg(),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(isNight ? 0.45 : 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        // avatar row
                        Row(
                          children: [
                            Container(
                              width: 86,
                              height: 86,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white24, width: 2),
                                image: const DecorationImage(
                                  fit: BoxFit.cover,
                                  image: NetworkImage(
                                      'https://i.pravatar.cc/300'), // placeholder avatar
                                ),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.15),
                                      blurRadius: 8,
                                      offset: const Offset(0, 6)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("Ahmad Nawaz Ali",
                                      style: TextStyle(
                                        color: _textColor(),
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      )),
                                  const SizedBox(height: 4),
                                  Text("@ahmad.nawaz.ali",
                                      style:
                                          TextStyle(color: _muted(), fontSize: 13)),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _smallStat("Following", "210"),
                                      const SizedBox(width: 12),
                                      _smallStat("Followers", "359k"),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // personal info small chips
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _infoChip(Icons.email, "info@email.com", isNight),
                            _infoChip(Icons.phone, "+92 302 536 3545", isNight),
                            _infoChip(Icons.location_on, "Lahore", isNight),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // personal details list - imitates the UI in the image
                  _sectionHeader("Personal Info", isNight),
                  const SizedBox(height: 8),
                  _infoRow("Date of birth", "21 Sep 2001", isNight),
                  _infoRow("Gender", "Male", isNight),
                  _infoRow("Profession", "Product Designer", isNight),
                  const SizedBox(height: 12),

                  _sectionHeader("Languages & Places", isNight),
                  const SizedBox(height: 8),
                  _infoRow("Languages", "English, Urdu", isNight),
                  _infoRow("Places", "Lahore, Islamabad", isNight),
                  const SizedBox(height: 12),

                  _sectionHeader("Settings", isNight),
                  const SizedBox(height: 8),
                  _tile(Icons.lock, "Privacy", isNight),
                  _tile(Icons.info, "Information", isNight),
                  _tile(Icons.logout, "Log out", isNight),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // UI Helpers
  Widget _smallStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: TextStyle(
                color: _textColor(), fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: TextStyle(color: _muted(), fontSize: 12)),
      ],
    );
  }

  Widget _infoChip(IconData icon, String text, bool night) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
          color: night ? const Color(0xFF0E1620) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24)),
      child: Row(
        children: [
          Icon(icon, size: 16, color: night ? Colors.amber : Colors.blueAccent),
          const SizedBox(width: 8),
          Text(text, style: TextStyle(color: night ? Colors.white70 : Colors.black87)),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, bool night) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: TextStyle(
                color: night ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600)),
        Text("Edit", style: TextStyle(color: Colors.blueAccent)),
      ],
    );
  }

  Widget _infoRow(String label, String value, bool night) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: night ? const Color(0xFF071422) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(night ? 0.3 : 0.03),
              blurRadius: 6,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
              child: Text(label,
                  style: TextStyle(color: _muted(), fontWeight: FontWeight.w600))),
          const SizedBox(width: 8),
          Text(value, style: TextStyle(color: _textColor())),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String label, bool night) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: night ? Colors.amber : Colors.blueAccent),
      title: Text(label, style: TextStyle(color: _textColor())),
      trailing: Icon(Icons.chevron_right, color: _muted()),
      onTap: () {
        // add actions here
      },
    );
  }

  // Quadratic bezier helper for plane path
  Offset _quadraticBezier(Offset a, Offset c, Offset b, double t) {
    final x = math.pow(1 - t, 2) * a.dx +
        2 * (1 - t) * t * c.dx +
        math.pow(t, 2) * b.dx;
    final y = math.pow(1 - t, 2) * a.dy +
        2 * (1 - t) * t * c.dy +
        math.pow(t, 2) * b.dy;
    return Offset(x.toDouble(), y.toDouble());
  }
}

// Custom painter for clouds
class _CloudPainter extends CustomPainter {
  final double progress;
  _CloudPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.08 + 0.12 * (1 - progress));
    final r = size.width * 0.12;
    for (int i = 0; i < 5; i++) {
      final dx = (i + 0.3) / 5 * size.width + (math.sin(progress * 2 * math.pi + i) * 20);
      final dy = size.height * (0.08 + i * 0.03);
      canvas.drawCircle(Offset(dx, dy), r + i * 6, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CloudPainter old) => old.progress != progress;
}

// Custom painter for stars
class _StarPainter extends CustomPainter {
  final double progress;
  _StarPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(42);
    final starPaint = Paint()..color = Colors.white.withOpacity(0.85 - 0.4 * progress);
    for (int i = 0; i < 60; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height * 0.45;
      canvas.drawCircle(Offset(x, y), rand.nextDouble() * 1.6, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter old) => old.progress != progress;
}
