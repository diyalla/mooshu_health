import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/patient.dart';
import '../models/medical_record.dart';
import '../services/api_service.dart';
import '../widgets/empty_state.dart';

class VitalsChartScreen extends StatefulWidget {
  final Patient patient;
  const VitalsChartScreen({super.key, required this.patient});

  @override
  State<VitalsChartScreen> createState() => _VitalsChartScreenState();
}

class _VitalsChartScreenState extends State<VitalsChartScreen> {
  late Future<List<MedicalRecord>> _futureRecords;
  String _selectedVital = 'Blood Pressure';

  static const _vitals = [
    'Blood Pressure',
    'Heart Rate',
    'Oxygen Saturation',
    'Temperature',
  ];

  @override
  void initState() {
    super.initState();
    _futureRecords = ApiService.fetchMedicalRecords(widget.patient.id);
  }

  // ── Data helpers ────────────────────────────────────────────────────────────

  List<MedicalRecord> _withVital(List<MedicalRecord> all) {
    return all.reversed.where((r) {
      switch (_selectedVital) {
        case 'Blood Pressure':
          return r.bloodPressureSystolic != null ||
              r.bloodPressureDiastolic != null;
        case 'Heart Rate':        return r.heartRate        != null;
        case 'Oxygen Saturation': return r.oxygenSaturation != null;
        case 'Temperature':       return r.temperature      != null;
        default:                  return false;
      }
    }).toList();
  }

  double _yMin(String vital) {
    switch (vital) {
      case 'Blood Pressure':     return 40;
      case 'Heart Rate':         return 30;
      case 'Oxygen Saturation':  return 80;
      case 'Temperature':        return 34;
      default:                   return 0;
    }
  }

  double _yMax(String vital) {
    switch (vital) {
      case 'Blood Pressure':     return 220;
      case 'Heart Rate':         return 160;
      case 'Oxygen Saturation':  return 102;
      case 'Temperature':        return 42;
      default:                   return 100;
    }
  }

  String _unit(String vital) {
    switch (vital) {
      case 'Blood Pressure':     return 'mmHg';
      case 'Heart Rate':         return 'bpm';
      case 'Oxygen Saturation':  return '%';
      case 'Temperature':        return '°C';
      default:                   return '';
    }
  }

  // ── Chart data ──────────────────────────────────────────────────────────────

  List<LineChartBarData> _buildBars(List<MedicalRecord> records) {
    if (_selectedVital == 'Blood Pressure') {
      // Two lines: systolic (red) and diastolic (orange)
      final systolicSpots = <FlSpot>[];
      final diastolicSpots = <FlSpot>[];
      for (int i = 0; i < records.length; i++) {
        final r = records[i];
        if (r.bloodPressureSystolic != null) {
          systolicSpots.add(FlSpot(i.toDouble(), r.bloodPressureSystolic!.toDouble()));
        }
        if (r.bloodPressureDiastolic != null) {
          diastolicSpots.add(FlSpot(i.toDouble(), r.bloodPressureDiastolic!.toDouble()));
        }
      }
      return [
        if (systolicSpots.isNotEmpty)
          _bar(systolicSpots, const Color(0xFFE74C3C)),
        if (diastolicSpots.isNotEmpty)
          _bar(diastolicSpots, const Color(0xFFF39C12)),
      ];
    }

    // Single line for all other vitals
    final spots = <FlSpot>[];
    for (int i = 0; i < records.length; i++) {
      final r = records[i];
      double? value;
      switch (_selectedVital) {
        case 'Heart Rate':        value = r.heartRate?.toDouble();        break;
        case 'Oxygen Saturation': value = r.oxygenSaturation;             break;
        case 'Temperature':       value = r.temperature;                  break;
      }
      if (value != null) spots.add(FlSpot(i.toDouble(), value));
    }
    return [_bar(spots, const Color(0xFF20A39E))];
  }

  LineChartBarData _bar(List<FlSpot> spots, Color color) => LineChartBarData(
        spots: spots,
        isCurved: spots.length > 2,
        color: color,
        barWidth: 3,
        dotData: FlDotData(
          show: true,
          getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
            radius: 5,
            color: color,
            strokeColor: Colors.white,
            strokeWidth: 2,
          ),
        ),
        belowBarData: BarAreaData(
          show: true,
          color: color.withOpacity(0.08),
        ),
      );

  // ── Summary stats ───────────────────────────────────────────────────────────

  Map<String, String> _stats(List<MedicalRecord> records) {
    List<double> values = [];
    for (final r in records) {
      switch (_selectedVital) {
        case 'Blood Pressure':
          if (r.bloodPressureSystolic != null) {
            values.add(r.bloodPressureSystolic!.toDouble());
          }
          break;
        case 'Heart Rate':        if (r.heartRate        != null) values.add(r.heartRate!.toDouble());        break;
        case 'Oxygen Saturation': if (r.oxygenSaturation != null) values.add(r.oxygenSaturation!);            break;
        case 'Temperature':       if (r.temperature      != null) values.add(r.temperature!);                 break;
      }
    }
    if (values.isEmpty) return {};
    values.sort();
    final avg = values.reduce((a, b) => a + b) / values.length;
    final unit = _unit(_selectedVital);
    return {
      'Min': '${values.first.toStringAsFixed(1)} $unit',
      'Avg': '${avg.toStringAsFixed(1)} $unit',
      'Max': '${values.last.toStringAsFixed(1)} $unit',
    };
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Vitals Trend — ${widget.patient.name}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
      body: FutureBuilder<List<MedicalRecord>>(
        future: _futureRecords,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final allRecords = snapshot.data ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vital selector
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Select Vital',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? const Color(0xFFB0BEC5)
                                : const Color(0xFF6B7A8C),
                          )),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _selectedVital,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF1E1E1E)
                              : const Color(0xFFEEF2F6),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                        ),
                        items: _vitals
                            .map((v) => DropdownMenuItem(
                                value: v, child: Text(v)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedVital = v);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Chart card
                Builder(builder: (_) {
                  final records = _withVital(allRecords);

                  if (records.isEmpty) {
                    return Container(
                      width: double.infinity,
                      height: 220,
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const EmptyState(
                        icon: Icons.show_chart_rounded,
                        title: 'No Data Yet',
                        message: 'Add records with this vital to see the trend.',
                      ),
                    );
                  }

                  if (records.length < 2) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const EmptyState(
                        icon: Icons.show_chart_rounded,
                        title: 'Need More Data',
                        message: 'At least 2 records with this vital are needed to draw a trend chart.',
                      ),
                    );
                  }

                  final bars  = _buildBars(records);
                  final stats = _stats(records);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Legend (Blood Pressure only)
                      if (_selectedVital == 'Blood Pressure')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              _legendDot(const Color(0xFFE74C3C)),
                              const SizedBox(width: 6),
                              const Text('Systolic',
                                  style: TextStyle(fontSize: 13)),
                              const SizedBox(width: 16),
                              _legendDot(const Color(0xFFF39C12)),
                              const SizedBox(width: 6),
                              const Text('Diastolic',
                                  style: TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),

                      // Chart
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: SizedBox(
                          height: 240,
                          child: LineChart(
                            LineChartData(
                              minX: 0,
                              maxX: (records.length - 1).toDouble(),
                              minY: _yMin(_selectedVital),
                              maxY: _yMax(_selectedVital),
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (v) => FlLine(
                                  color: isDark
                                      ? const Color(0xFF2A2A2A)
                                      : const Color(0xFFEEEEEE),
                                  strokeWidth: 1,
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 1,
                                    getTitlesWidget: (value, meta) {
                                      final i = value.toInt();
                                      if (i < 0 || i >= records.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          'R${i + 1}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark
                                                ? const Color(0xFFB0BEC5)
                                                : const Color(0xFF6B7A8C),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 42,
                                    getTitlesWidget: (value, meta) => Text(
                                      value.toInt().toString(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark
                                            ? const Color(0xFFB0BEC5)
                                            : const Color(0xFF6B7A8C),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              lineBarsData: bars,
                              lineTouchData: LineTouchData(
                                touchTooltipData: LineTouchTooltipData(
                                  getTooltipColor: (_) => isDark
                                      ? const Color(0xFF1E1E1E)
                                      : Colors.white,
                                  getTooltipItems: (spots) => spots.map((s) {
                                    final i = s.x.toInt();
                                    final date = i < records.length
                                        ? records[i].date
                                        : '';
                                    return LineTooltipItem(
                                      '${s.y.toStringAsFixed(1)} ${_unit(_selectedVital)}\n$date',
                                      TextStyle(
                                        color: s.bar.color,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Summary stats
                      Row(
                        children: stats.entries.map((e) => Expanded(
                          child: Container(
                            margin: EdgeInsets.only(
                              right: e.key == 'Max' ? 0 : 10,
                            ),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              children: [
                                Text(e.key,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? const Color(0xFFB0BEC5)
                                          : const Color(0xFF6B7A8C),
                                      fontWeight: FontWeight.bold,
                                    )),
                                const SizedBox(height: 6),
                                Text(e.value,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF0E2A40),
                                    )),
                              ],
                            ),
                          ),
                        )).toList(),
                      ),
                    ],
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _legendDot(Color color) => Container(
        width: 12, height: 12,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
