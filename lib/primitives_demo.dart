import 'package:flutter/material.dart';

/// Small device demo for the activity's primitive and paint-order exercises.
void main() => runApp(const MaterialApp(home: PrimitivesDemo()));

class PrimitivesDemo extends StatefulWidget {
  const PrimitivesDemo({super.key});

  @override
  State<PrimitivesDemo> createState() => _PrimitivesDemoState();
}

class _PrimitivesDemoState extends State<PrimitivesDemo> {
  bool hatBehind = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Primitive exercises')),
      body: Column(
        children: [
          const Text('Three concentric circles'),
          const Expanded(
            child: CustomPaint(size: Size.infinite, painter: BullseyePainter()),
          ),
          SwitchListTile(
            title: const Text('Draw hat before face'),
            value: hatBehind,
            onChanged: (value) => setState(() => hatBehind = value),
          ),
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: HatOrderPainter(hatBehind: hatBehind),
            ),
          ),
        ],
      ),
    );
  }
}

class BullseyePainter extends CustomPainter {
  const BullseyePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.38;
    for (final (scale, color) in [
      (1.0, Colors.indigo),
      (0.67, Colors.amber),
      (0.33, Colors.pink),
    ]) {
      canvas.drawCircle(center, radius * scale, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant BullseyePainter oldDelegate) => false;
}

class HatOrderPainter extends CustomPainter {
  const HatOrderPainter({required this.hatBehind});

  final bool hatBehind;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.34;
    final hat = Rect.fromCenter(
      center: c + Offset(0, -r * 0.75),
      width: r * 1.15,
      height: r * 0.65,
    );
    final hatPaint = Paint()..color = Colors.indigo;
    if (hatBehind) canvas.drawRect(hat, hatPaint);
    canvas.drawCircle(c, r, Paint()..color = Colors.amber);
    canvas.drawCircle(
      c + Offset(-r * 0.3, -r * 0.1),
      r * 0.1,
      Paint()..color = Colors.black87,
    );
    canvas.drawCircle(
      c + Offset(r * 0.3, -r * 0.1),
      r * 0.1,
      Paint()..color = Colors.black87,
    );
    if (!hatBehind) canvas.drawRect(hat, hatPaint);
  }

  @override
  bool shouldRepaint(covariant HatOrderPainter oldDelegate) =>
      oldDelegate.hatBehind != hatBehind;
}
