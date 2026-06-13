import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/constants.dart';
import '../services/database_service.dart';
import '../models/finger_data.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _db = DatabaseService();
  bool _isLoading = true;
  String _reportText = '';

  @override
  void initState() {
    super.initState();
    _generateReport();
  }

  Future<void> _generateReport() async {
    final sessions = await _db.getAllSessions();

    if (sessions.isEmpty) {
      setState(() {
        _reportText = 'No data available for report generation.';
        _isLoading = false;
      });
      return;
    }

    final Map<String, List<double>> fingerValues = {};
    for (final name in AppConstants.fingerNamesFull) {
      fingerValues[name] = [];
    }

    for (final session in sessions) {
      for (final reading in session.readings) {
        fingerValues[reading.fingerName]!.add(reading.maxValue);
      }
    }

    final Map<String, double> minValues = {};
    final Map<String, double> maxValues = {};
    final Map<String, double> growth = {};

    for (final entry in fingerValues.entries) {
      if (entry.value.isEmpty) continue;
      minValues[entry.key] = entry.value.reduce((a, b) => a < b ? a : b);
      maxValues[entry.key] = entry.value.reduce((a, b) => a > b ? a : b);
      growth[entry.key] = maxValues[entry.key]! - minValues[entry.key]!;
    }

    double avgGrowth = growth.values.isEmpty 
      ? 0 
      : growth.values.reduce((a, b) => a + b) / growth.length;
    double avgGrowthPercent = (avgGrowth / 150.0) * 100;

    final lastSession = sessions.first;
    final lastAvg = lastSession.readings.map((r) => r.maxValue).reduce((a, b) => a + b) / 
                    lastSession.readings.length;

    final norm = AppConstants.getNorm(lastAvg);
    final recommendations = AppConstants.getRecommendations(norm);
    final progress = avgGrowthPercent >= 0 ? 'Positive' : 'Negative';

    final firstDate = sessions.last.date;
    final lastDate = sessions.first.date;

    setState(() {
      _reportText = '''Period: ${DateFormat('dd.MM.yyyy').format(firstDate)} - ${DateFormat('dd.MM.yyyy').format(lastDate)}

Progress by finger:
Thumb: ${growth['Thumb']?.toStringAsFixed(1) ?? '0.0'} N
Index: ${growth['Index Finger']?.toStringAsFixed(1) ?? '0.0'} N
Middle: ${growth['Middle Finger']?.toStringAsFixed(1) ?? '0.0'} N
Ring: ${growth['Ring Finger']?.toStringAsFixed(1) ?? '0.0'} N
Pinky: ${growth['Pinky']?.toStringAsFixed(1) ?? '0.0'} N

Average growth: ${avgGrowthPercent.toStringAsFixed(1)}%
Recovery trend: $progress
Patient condition: $norm

Recommendations:
$recommendations''';
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report'),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.medical_services, color: Colors.teal, size: 28),
                        SizedBox(width: 12),
                        Text(
                          'Medical Report',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Text(
                      _reportText,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }
}
