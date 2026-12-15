import 'package:flutter/material.dart';

import 'main.dart';

/// Diagnostic entry point for comparing repaint decisions on a device.
void main() => runApp(const MaterialApp(home: RepaintProbe()));

class RepaintProbe extends StatefulWidget {
  const RepaintProbe({super.key});

  @override
  State<RepaintProbe> createState() => _RepaintProbeState();
}

class _RepaintProbeState extends State<RepaintProbe> {
  double mood = 0.8;
  int builds = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Repaint comparison')),
      body: Column(
        children: [
          Text('Parent updates: $builds'),
          Expanded(
            child: Row(
              children: [
                for (final always in [true, false])
                  Expanded(
                    child: Column(
                      children: [
                        Text(always ? 'Always true' : 'Compare fields'),
                        Expanded(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: ProbePainter(mood: mood, always: always),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Slider(value: mood, onChanged: (v) => setState(() => mood = v)),
          TextButton(
            onPressed: () => setState(() => builds++),
            child: const Text('Rebuild unchanged'),
          ),
        ],
      ),
    );
  }
}

class ProbePainter extends CustomPainter {
  const ProbePainter({required this.mood, required this.always});

  final double mood;
  final bool always;

  @override
  void paint(Canvas canvas, Size size) {
    debugPrint('[repaint-probe] paint ${always ? 'always' : 'compare'}');
    SmileyPainter(config: FaceConfig(mood: mood)).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant ProbePainter oldDelegate) {
    final result =
        always ||
        SmileyPainter(config: FaceConfig(mood: mood)).shouldRepaint(
          SmileyPainter(config: FaceConfig(mood: oldDelegate.mood)),
        );
    debugPrint(
      '[repaint-probe] decide ${always ? 'always' : 'compare'} $result',
    );
    return result;
  }
}
