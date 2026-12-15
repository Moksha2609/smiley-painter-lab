// In-Class Activity 06 — Drawing with Flutter
// Student: Lakshmi Mokshagna Annam
// Date: December 15, 2026

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';

void main() => runApp(const SmileyApp());

enum FaceType { classic, sleepy, surprised }

enum Accessory { hat, glasses, mustache }

@immutable
class FaceConfig {
  const FaceConfig({
    this.mood = 0.8,
    this.eyeScale = 1,
    this.eyeSpread = 0.35,
    this.blush = true,
    this.color,
    this.face = FaceType.classic,
    this.accessories = const {},
  });

  final double mood;
  final double eyeScale;
  final double eyeSpread;
  final bool blush;
  final Color? color;
  final FaceType face;
  final Set<Accessory> accessories;

  Color get faceColor =>
      color ??
      (mood < 0.35
          ? const Color(0xFF8CCCEF)
          : mood <= 0.7
          ? const Color(0xFFFFD46B)
          : const Color(0xFFFFB94F));

  FaceConfig copyWith({
    double? mood,
    double? eyeScale,
    double? eyeSpread,
    bool? blush,
    Color? color,
    bool clearColor = false,
    FaceType? face,
    Set<Accessory>? accessories,
  }) => FaceConfig(
    mood: mood ?? this.mood,
    eyeScale: eyeScale ?? this.eyeScale,
    eyeSpread: eyeSpread ?? this.eyeSpread,
    blush: blush ?? this.blush,
    color: clearColor ? null : color ?? this.color,
    face: face ?? this.face,
    accessories: accessories ?? this.accessories,
  );
}

class SmileyApp extends StatelessWidget {
  const SmileyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smiley Painter Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3957A5)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
      ),
      home: const DrawingPlayground(),
    );
  }
}

class DrawingPlayground extends StatefulWidget {
  const DrawingPlayground({super.key});

  @override
  State<DrawingPlayground> createState() => _DrawingPlaygroundState();
}

class _DrawingPlaygroundState extends State<DrawingPlayground> {
  FaceConfig config = const FaceConfig();
  final List<FaceConfig> history = [];
  final math.Random random = math.Random();

  static const presets = [
    Color(0xFF8CCCEF),
    Color(0xFFFFD46B),
    Color(0xFFFFA59D),
    Color(0xFFBDA9F4),
  ];

  void change(FaceConfig next) {
    setState(() {
      history.add(config);
      config = next;
    });
  }

  void feedback(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void cycleFace() {
    final next =
        FaceType.values[(config.face.index + 1) % FaceType.values.length];
    change(config.copyWith(face: next));
    feedback('Face changed to ${next.name}');
  }

  void randomize() {
    final mood = random.nextDouble();
    final color = presets[random.nextInt(presets.length)];
    change(config.copyWith(mood: mood, color: color));
    feedback('Mood and color randomized');
  }

  void undo() {
    if (history.isEmpty) return;
    setState(() => config = history.removeLast());
    feedback('Previous configuration restored');
  }

  void toggle(Accessory accessory) {
    final next = Set<Accessory>.of(config.accessories);
    if (!next.remove(accessory)) next.add(accessory);
    change(config.copyWith(accessories: Set.unmodifiable(next)));
  }

  Widget stage() {
    return Semantics(
      label:
          'Interactive ${config.face.name} face. Tap to cycle, long press to randomize.',
      child: GestureDetector(
        key: const ValueKey('drawing-stage'),
        onTap: cycleFace,
        onLongPress: randomize,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE0E9FF), Color(0xFFE9E3FA)],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const CustomPaint(painter: StageDots()),
              Padding(
                padding: const EdgeInsets.all(12),
                child: CustomPaint(painter: SmileyPainter(config: config)),
              ),
              const Positioned(
                left: 16,
                top: 12,
                child: Text(
                  'CANVAS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: Color(0xFF495C90),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget sliderControl(
    String title,
    double value,
    double min,
    double max,
    FaceConfig Function(double) update,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(value.toStringAsFixed(2)),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          onChangeStart: (_) => history.add(config),
          onChanged: (v) => setState(() => config = update(v)),
        ),
      ],
    );
  }

  Widget controls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Face gallery',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        SegmentedButton<FaceType>(
          segments: [
            for (final face in FaceType.values)
              ButtonSegment(
                value: face,
                label: Text(
                  face.name[0].toUpperCase() + face.name.substring(1),
                ),
              ),
          ],
          selected: {config.face},
          onSelectionChanged: (selection) =>
              change(config.copyWith(face: selection.first)),
        ),
        const SizedBox(height: 20),
        sliderControl(
          'Mood',
          config.mood,
          0,
          1,
          (v) => config.copyWith(mood: v, clearColor: true),
        ),
        sliderControl(
          'Eye size',
          config.eyeScale,
          0.65,
          1.4,
          (v) => config.copyWith(eyeScale: v),
        ),
        sliderControl(
          'Eye spacing',
          config.eyeSpread,
          0.25,
          0.48,
          (v) => config.copyWith(eyeSpread: v),
        ),
        const SizedBox(height: 8),
        const Text('Face color', style: TextStyle(fontWeight: FontWeight.w600)),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('Auto'),
              selected: config.color == null,
              onSelected: (_) => change(config.copyWith(clearColor: true)),
            ),
            for (final color in presets)
              Semantics(
                label: 'Color preset ${presets.indexOf(color) + 1}',
                button: true,
                child: IconButton(
                  tooltip: 'Select color',
                  onPressed: () => change(config.copyWith(color: color)),
                  icon: CircleAvatar(
                    backgroundColor: color,
                    radius: 15,
                    child: config.color == color
                        ? const Icon(
                            Icons.check,
                            size: 18,
                            color: Colors.black87,
                          )
                        : null,
                  ),
                ),
              ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Blush'),
          value: config.blush,
          onChanged: (v) => change(config.copyWith(blush: v)),
        ),
        const Text(
          'Accessories',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final accessory in Accessory.values)
              IconButton(
                tooltip: accessory.name,
                isSelected: config.accessories.contains(accessory),
                onPressed: () => toggle(accessory),
                icon: Icon(switch (accessory) {
                  Accessory.hat => Icons.school_outlined,
                  Accessory.glasses => Icons.visibility_outlined,
                  Accessory.mustache => Icons.face_outlined,
                }),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smiley Painter Lab'),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: history.isEmpty ? null : undo,
            icon: const Icon(Icons.undo),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, bounds) {
            final wide =
                bounds.maxWidth > 650 && bounds.maxWidth > bounds.maxHeight;
            if (wide) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: stage()),
                    const SizedBox(width: 20),
                    Expanded(child: SingleChildScrollView(child: controls())),
                  ],
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: (bounds.maxHeight * 0.42).clamp(220.0, 360.0),
                        child: stage(),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          'Tap to cycle · Long-press to randomize',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      controls(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class StageDots extends CustomPainter {
  const StageDots();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x25485B90);
    for (double y = 12; y < size.height; y += 18) {
      for (double x = 12; x < size.width; x += 18) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant StageDots oldDelegate) => false;
}

class SmileyPainter extends CustomPainter {
  const SmileyPainter({required this.config});

  final FaceConfig config;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.38;
    if (r <= 0) return;
    const ink = Color(0xFF28283B);
    final fill = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.45, -0.55),
        radius: 1.5,
        colors: [
          Color.lerp(config.faceColor, Colors.white, 0.36)!,
          config.faceColor,
        ],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.035
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final solid = Paint()..color = ink;

    canvas.drawCircle(
      c + Offset(0, r * 0.055),
      r,
      Paint()..color = const Color(0x28282840),
    );
    canvas.drawCircle(c, r, fill);
    canvas.drawCircle(c, r, stroke);

    final eyeY = c.dy - r * 0.20;
    final dx = r * config.eyeSpread;
    final eyeR = r * 0.105 * config.eyeScale;
    for (final sign in [-1.0, 1.0]) {
      final eye = Offset(c.dx + sign * dx, eyeY);
      if (config.face == FaceType.sleepy) {
        canvas.drawArc(
          Rect.fromCenter(center: eye, width: eyeR * 3, height: eyeR * 1.8),
          0.12 * math.pi,
          0.76 * math.pi,
          false,
          stroke,
        );
      } else {
        final radius = config.face == FaceType.surprised ? eyeR * 1.4 : eyeR;
        canvas.drawCircle(eye, radius, solid);
        canvas.drawCircle(
          eye + Offset(-radius * 0.28, -radius * 0.32),
          radius * 0.22,
          Paint()..color = Colors.white,
        );
      }
    }

    if (config.blush) {
      final blush = Paint()..color = const Color(0x88F26C83);
      for (final sign in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(sign * r * 0.62, r * 0.13),
            width: r * 0.30,
            height: r * 0.15,
          ),
          blush,
        );
      }
    }

    if (config.face == FaceType.surprised) {
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(0, r * 0.39),
          width: r * 0.30,
          height: r * 0.40,
        ),
        solid,
      );
    } else {
      final strength = (config.mood - 0.5).abs() * 2;
      final sleepy = config.face == FaceType.sleepy;
      final mouth = Rect.fromCenter(
        center: c + Offset(0, r * (sleepy ? 0.40 : 0.27)),
        width: r * (sleepy ? 0.43 : 0.95),
        height: r * (0.10 + strength * (sleepy ? 0.12 : 0.56)),
      );
      final happy = config.mood >= 0.5 || sleepy;
      canvas.drawArc(
        mouth,
        (happy ? 0.08 : 1.08) * math.pi,
        0.84 * math.pi,
        false,
        stroke,
      );
    }

    if (config.accessories.contains(Accessory.mustache)) {
      final path = Path()
        ..moveTo(c.dx, c.dy + r * 0.13)
        ..quadraticBezierTo(
          c.dx - r * 0.18,
          c.dy - r * 0.01,
          c.dx - r * 0.37,
          c.dy + r * 0.22,
        )
        ..quadraticBezierTo(
          c.dx - r * 0.16,
          c.dy + r * 0.29,
          c.dx,
          c.dy + r * 0.18,
        )
        ..quadraticBezierTo(
          c.dx + r * 0.16,
          c.dy + r * 0.29,
          c.dx + r * 0.37,
          c.dy + r * 0.22,
        )
        ..quadraticBezierTo(
          c.dx + r * 0.18,
          c.dy - r * 0.01,
          c.dx,
          c.dy + r * 0.13,
        )
        ..close();
      canvas.drawPath(path, solid);
    }
    if (config.accessories.contains(Accessory.glasses)) {
      for (final sign in [-1.0, 1.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(c.dx + sign * dx, eyeY),
              width: r * 0.52,
              height: r * 0.38,
            ),
            Radius.circular(r * 0.10),
          ),
          stroke,
        );
      }
      canvas.drawLine(
        Offset(c.dx - dx + r * 0.26, eyeY),
        Offset(c.dx + dx - r * 0.26, eyeY),
        stroke,
      );
    }
    if (config.accessories.contains(Accessory.hat)) {
      final hat = Paint()..color = const Color(0xFF3957A5);
      final top = Rect.fromCenter(
        center: c + Offset(0, -r * 0.95),
        width: r * 0.85,
        height: r * 0.50,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(top, Radius.circular(r * 0.07)),
        hat,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: c + Offset(0, -r * 0.72),
            width: r * 1.28,
            height: r * 0.11,
          ),
          Radius.circular(r * 0.05),
        ),
        hat,
      );
    }
  }

  @override
  bool shouldRepaint(covariant SmileyPainter oldDelegate) {
    final old = oldDelegate.config;
    return old.mood != config.mood ||
        old.eyeScale != config.eyeScale ||
        old.eyeSpread != config.eyeSpread ||
        old.blush != config.blush ||
        old.faceColor != config.faceColor ||
        old.face != config.face ||
        !setEquals(old.accessories, config.accessories);
  }
}
