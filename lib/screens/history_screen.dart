import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/constants.dart';
import '../services/database_service.dart';
import '../models/finger_data.dart';
import 'report_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _db = DatabaseService();
  List<Session> _sessions = [];
  String _selectedFinger = 'Thumb';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    final sessions = await _db.getAllSessions();
    setState(() {
      _sessions = sessions;
      _isLoading = false;
    });
  }

  List<FlSpot> _getChartData() {
    final spots = <FlSpot>[];
    int index = 0;

    for (final session in _sessions.reversed) {
      for (final reading in session.readings) {
        if (reading.fingerName == _selectedFinger) {
          spots.add(FlSpot(index.toDouble(), reading.maxValue));
          index++;
          break;
        }
      }
    }

    return spots;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Training History'),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: DropdownButtonFormField<String>(
                    value: _selectedFinger,
                    decoration: const InputDecoration(
                      labelText: 'Select Finger',
                      border: OutlineInputBorder(),
                    ),
                    items: AppConstants.fingerNamesFull.map((name) {
                      return DropdownMenuItem(value: name, child: Text(name));
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedFinger = value!);
                    },
                  ),
                ),

                SizedBox(
                  height: 280,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 50,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '${value.toInt()} N',
                                  style: const TextStyle(fontSize: 10),
                                );
                              },
                            ),
                          ),
                          bottomTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(show: true),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _getChartData(),
                            isCurved: true,
                            color: Colors.teal,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.teal.withOpacity(0.2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const Divider(),

                // Sessions list
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _sessions.length,
                  itemBuilder: (context, index) {
                    final session = _sessions[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ExpansionTile(
                        title: Text(
                          '${session.hand == 'left' ? 'Left' : 'Right'} Hand - '
                          '${DateFormat('dd.MM.yyyy HH:mm').format(session.date)}',
                        ),
                        subtitle: Text(
                          'Max: ${session.readings.map((r) => '${r.maxValue.toStringAsFixed(1)}N').join(', ')}',
                        ),
                        children: session.readings.map((reading) {
                          return ListTile(
                            dense: true,
                            title: Text(reading.fingerName),
                            trailing: Text(
                              '${reading.value.toStringAsFixed(1)} N (max: ${reading.maxValue.toStringAsFixed(1)} N)',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ReportScreen()),
                    ),
                    icon: const Icon(Icons.assessment),
                    label: const Text('Generate Report'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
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
