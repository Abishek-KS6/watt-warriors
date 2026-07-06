import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selected = 'Week';
  final _tabs = ['Week', 'Month', 'Year'];

  // Data per tab
  final Map<String, List<double>> _chartData = {
    'Week': [320, 450, 380, 510, 620, 480, 390],
    'Month': [4200, 5100, 4800, 5600, 4900, 5300,
              4700, 5200, 4600, 5800, 5000, 4400],
    'Year': [48000, 52000, 47000, 55000, 61000,
             58000, 63000, 59000, 54000, 57000,
             50000, 53000],
  };

  final Map<String, List<String>> _labels = {
    'Week':  ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'Month': ['1','4','7','10','13','16','19',
              '22','25','28','31',''],
    'Year':  ['Jan','Feb','Mar','Apr','May','Jun',
              'Jul','Aug','Sep','Oct','Nov','Dec'],
  };

  final Map<String, Map<String, String>> _stats = {
    'Week': {
      'avg':     '756 kWh',
      'peak':    'Friday',
      'saved':   '12%',
      'co2':     '340',
    },
    'Month': {
      'avg':     '4,980 kWh',
      'peak':    'Week 3',
      'saved':   '8%',
      'co2':     '2,100',
    },
    'Year': {
      'avg':     '54,500 kWh',
      'peak':    'June',
      'saved':   '15%',
      'co2':     '24,800',
    },
  };

  @override
  Widget build(BuildContext context) {
    final data   = _chartData[_selected]!;
    final labels = _labels[_selected]!;
    final stats  = _stats[_selected]!;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Header ──────────────────────────────────────
            const Text('Analytics',
              style: TextStyle(fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.white)),
            const SizedBox(height: 20),

            // ── Tab Selector ─────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF252525),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2E2E2E)),
              ),
              child: Row(
                children: _tabs.map((tab) {
                  final sel = _selected == tab;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selected = tab),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.all(4),
                        padding:
                            const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: sel
                              ? const Color(0xFF00D4FF)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(tab,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: sel
                                ? Colors.black
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            // ── Chart Label ───────────────────────────────────
            Text(
              _selected == 'Week'
                  ? 'Weekly kWh Usage'
                  : _selected == 'Month'
                      ? 'Monthly kWh Usage'
                      : 'Yearly kWh Usage',
              style: const TextStyle(
                fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 12),

            // ── Bar Chart ─────────────────────────────────────
            Container(
              height: 200,
              padding: const EdgeInsets.fromLTRB(4, 16, 16, 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF2E2E2E)),
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: data.reduce(
                          (a, b) => a > b ? a : b) *
                      1.2,
                  barTouchData:
                      BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, meta) {
                          final i = val.toInt();
                          if (i < 0 || i >= labels.length)
                            return const SizedBox();
                          return Padding(
                            padding: const EdgeInsets.only(
                                top: 4),
                            child: Text(labels[i],
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.grey,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(data.length,
                      (i) {
                    final maxVal = data.reduce(
                        (a, b) => a > b ? a : b);
                    final ratio = data[i] / maxVal;
                    final color = ratio >= 0.85
                        ? const Color(0xFFFF4444)
                        : ratio >= 0.65
                            ? const Color(0xFFFFAA00)
                            : const Color(0xFF00D4FF);
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: data[i],
                          color: color,
                          width: _selected == 'Year'
                              ? 8
                              : 18,
                          borderRadius:
                              BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Stats Grid ────────────────────────────────────
            Row(children: [
              Expanded(child: _statCard(
                'Avg/Day', stats['avg']!,
                const Color(0xFF00D4FF))),
              const SizedBox(width: 12),
              Expanded(child: _statCard(
                'Peak Day', stats['peak']!,
                const Color(0xFFFF6B35))),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _statCard(
                'Saved', stats['saved']!,
                const Color(0xFF44CC88))),
              const SizedBox(width: 12),
              Expanded(child: _statCard(
                'CO₂ (kg)', stats['co2']!,
                const Color(0xFF44CC88))),
            ]),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2E2E2E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
            style: const TextStyle(
              fontSize: 11, color: Colors.grey,
              letterSpacing: 0.5)),
          const SizedBox(height: 6),
          Text(value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            )),
        ],
      ),
    );
  }
}