import 'package:flutter/material.dart';
import '../models/constants.dart';
import '../services/bluetooth_service.dart';
import '../services/database_service.dart';
import '../models/finger_data.dart';
import 'history_screen.dart';

class HandScreen extends StatefulWidget {
  const HandScreen({super.key});

  @override
  State<HandScreen> createState() => _HandScreenState();
}

class _HandScreenState extends State<HandScreen> {
  final _bluetooth = BluetoothService();
  final _db = DatabaseService();
  bool _isLeftHand = false;
  final List<double> _currentValues = List.filled(5, 0.0);
  final List<double> _maxValues = List.filled(5, 0.0);

  @override
  void initState() {
    super.initState();
    _listenToBluetooth();
  }

  void _listenToBluetooth() {
    _bluetooth.dataStream.listen((data) {
      if (!mounted) return;

      setState(() {
        for (int i = 0; i < 5; i++) {
          _currentValues[i] = data.pressures[i];
          if (data.pressures[i] > _maxValues[i]) {
            _maxValues[i] = data.pressures[i];
          }
        }
      });
    });
  }

  Color _getFingerColor(double pressure) {
    final intensity = (pressure / 150.0).clamp(0.0, 1.0);
    return Color.lerp(
      Colors.green.shade300,
      Colors.red.shade600,
      intensity,
    )!;
  }

  Future<void> _finishSession() async {
    final hand = _isLeftHand ? 'left' : 'right';
    final readings = <FingerReading>[];

    for (int i = 0; i < 5; i++) {
      readings.add(FingerReading(
        fingerName: AppConstants.fingerNamesFull[i],
        value: _currentValues[i],
        maxValue: _maxValues[i],
      ));
    }

    final session = Session(
      date: DateTime.now(),
      hand: hand,
      readings: readings,
    );

    await _db.saveSession(session);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session saved')),
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const HistoryScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Training'),
        backgroundColor: Colors.teal,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Right Hand')),
                  ButtonSegment(value: true, label: Text('Left Hand')),
                ],
                selected: {_isLeftHand},
                onSelectionChanged: (set) {
                  setState(() => _isLeftHand = set.first);
                },
              ),
            ),

            SizedBox(
              height: 350,
              child: Center(
                child: CustomPaint(
                  size: const Size(280, 320),
                  painter: RealisticHandPainter(
                    pressures: _currentValues,
                    isLeftHand: _isLeftHand,
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                children: List.generate(5, (index) {
                  final displayIndex = _isLeftHand ? index : 4 - index;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 110,
                          child: Text(
                            AppConstants.fingerNames[displayIndex],
                            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: (_currentValues[displayIndex] / 150.0).clamp(0.0, 1.0),
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation(
                                _getFingerColor(_currentValues[displayIndex]),
                              ),
                              minHeight: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 60,
                          child: Text(
                            '${_currentValues[displayIndex].toStringAsFixed(1)} N',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton.icon(
                onPressed: _finishSession,
                icon: const Icon(Icons.check_circle, size: 28),
                label: const Text(
                  'Finish Session',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class RealisticHandPainter extends CustomPainter {
  final List<double> pressures;
  final bool isLeftHand;

  RealisticHandPainter({required this.pressures, required this.isLeftHand});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final baseY = size.height * 0.75;

    // Palm
    final palmPaint = Paint()
      ..color = const Color(0xFFE8C4A0)
      ..style = PaintingStyle.fill;

    final palmOutline = Paint()
      ..color = const Color(0xFFD4A574)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw palm (rounded rectangle)
    final palmRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX, baseY - 30),
        width: 80,
        height: 70,
      ),
      const Radius.circular(20),
    );
    canvas.drawRRect(palmRect, palmPaint);
    canvas.drawRRect(palmRect, palmOutline);

    // Finger definitions: [xOffset, yOffset, width, height, angle]
    // From pinky to thumb
    final fingerDefs = [
      [-35.0, -75.0, 14.0, 55.0, 0.15],   // Pinky
      [-18.0, -90.0, 16.0, 70.0, 0.08],    // Ring
      [0.0, -95.0, 17.0, 75.0, 0.0],       // Middle
      [18.0, -85.0, 16.0, 65.0, -0.08],    // Index
      [38.0, -55.0, 18.0, 45.0, -0.35],    // Thumb
    ];

    final orderedDefs = isLeftHand 
      ? fingerDefs.reversed.toList() 
      : fingerDefs;

    for (int i = 0; i < 5; i++) {
      final def = orderedDefs[i];
      final pressure = pressures[i];
      final color = _getFingerColor(pressure);

      _drawFinger(
        canvas,
        centerX + def[0],
        baseY + def[1],
        def[2],
        def[3],
        def[4],
        color,
        pressure,
      );
    }
  }

  void _drawFinger(Canvas canvas, double x, double y, double width, double height, 
      double angle, Color color, double pressure) {

    final fingerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = const Color(0xFFD4A574)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);

    // Finger shape (rounded rect)
    final fingerRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset.zero,
        width: width,
        height: height,
      ),
      Radius.circular(width / 2),
    );

    canvas.drawRRect(fingerRect, fingerPaint);
    canvas.drawRRect(fingerRect, outlinePaint);

    // Pressure indicator (glow)
    if (pressure > 5) {
      final glowPaint = Paint()
        ..color = color.withOpacity(0.3)
        ..style = PaintingStyle.fill;

      final glowRadius = width * 0.8 + (pressure / 150.0) * 10;
      canvas.drawCircle(Offset(0, -height * 0.3), glowRadius, glowPaint);
    }

    // Fingernail
    final nailPaint = Paint()
      ..color = const Color(0xFFFFF0E0)
      ..style = PaintingStyle.fill;

    final nailRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, -height * 0.35),
        width: width * 0.6,
        height: width * 0.5,
      ),
      Radius.circular(width * 0.25),
    );
    canvas.drawRRect(nailRect, nailPaint);

    canvas.restore();
  }

  Color _getFingerColor(double pressure) {
    final intensity = (pressure / 150.0).clamp(0.0, 1.0);
    return Color.lerp(
      const Color(0xFFE8C4A0), // Skin tone
      Colors.red.shade600,
      intensity,
    )!;
  }

  @override
  bool shouldRepaint(covariant RealisticHandPainter old) => true;
}
