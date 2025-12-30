import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'dart:math' as math;

class FlightMap extends StatefulWidget {
  const FlightMap({super.key});

  @override
  State<FlightMap> createState() => _FlightMapState();
}

class _FlightMapState extends State<FlightMap>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  Timer? _timer;
  double progress = 0.0;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 8));
    _animation = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic));

    _controller.repeat(reverse: false);

    // simulate progress
    _timer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      setState(() {
        progress += 0.02;
        if (progress >= 1) progress = 0;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: CustomPaint(
        painter: _FlightMapPainter(_animation.value),
        child: Container(),
      ),
    );
  }
}

class _FlightMapPainter extends CustomPainter {
  final double progress;

  _FlightMapPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = Colors.blueAccent
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final paintCircle = Paint()
      ..color = Colors.redAccent
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(30, size.height - 40)
      ..quadraticBezierTo(size.width / 2, 40, size.width - 30, size.height - 40);

    canvas.drawPath(path, paintLine);

    // ✈️ simulate airplane
    final pathMetrics = path.computeMetrics().first;
    final position = pathMetrics.getTangentForOffset(
      pathMetrics.length * progress,
    )!;
    canvas.drawCircle(position.position, 6, paintCircle);

    // airplane icon rotated
    final airplane = const Icon(Icons.flight, color: Colors.black, size: 20);
    final pictureRecorder = PictureRecorder();
    final tempCanvas = Canvas(pictureRecorder);
    airplane.paint(tempCanvas, Offset.zero);
  }

  @override
  bool shouldRepaint(covariant _FlightMapPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

extension on Icon {
  void paint(Canvas tempCanvas, Offset zero) {}
}
