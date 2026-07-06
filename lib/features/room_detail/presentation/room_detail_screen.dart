import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../providers/room_provider.dart';

class RoomDetailScreen extends ConsumerWidget {
  const RoomDetailScreen({super.key, required this.roomId});
  final String roomId;

  // Fallback data for rooms not in Firestore
  double get _fallbackPercent {
    switch (roomId) {
      case 'lab_301': case '301': return 0.88;
      case '302': return 0.72;
      case '303': return 0.35;
      case '304': return 0.28;
      case '305': return 0.91;
      case '306': return 0.45;
      case '307': return 0.61;
      case 'hall_b': case 'B201': return 0.65;
      case 'B202': return 0.33;
      case 'B203': return 0.80;
      case 'B204': return 0.44;
      case 'library': case 'C101': return 0.40;
      case '201': return 0.30;
      case '202': return 0.42;
      case '203': return 0.78;
      case '204': return 0.85;
      case '205': return 0.22;
      case '206': return 0.55;
      case '207': return 0.67;
      case '208': return 0.39;
      default: return 0.50;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomAsync = ref.watch(roomStreamProvider(roomId));

    return roomAsync.when(
      loading: () => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text('Room $roomId'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios,
                color: AppColors.textPrimary, size: 18),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(
              color: AppColors.primary),
        ),
      ),
      error: (_, __) =>
          _buildBody(context, {}, _fallbackPercent),
      data: (room) {
        final percent = room.isEmpty
            ? _fallbackPercent
            : (room['usagePercent'] ?? _fallbackPercent)
                .toDouble();
        return _buildBody(context, room, percent);
      },
    );
  }

  Widget _buildBody(BuildContext context,
      Map<String, dynamic> room, double percent) {
    final roomName = room['name'] ?? 'Room $roomId';
    final currentKw = room['currentKw'] ??
        (4.2 * percent / 0.88);
    final todayKwh = room['todayKwh'] ??
        (38 * percent / 0.88);
    final deviceCount =
        room['deviceCount'] ?? 12;

    final status = percent >= 0.75
        ? 'High'
        : percent >= 0.50
            ? 'Medium'
            : 'Normal';
    final statusColor = percent >= 0.75
        ? AppColors.energyHigh
        : percent >= 0.50
            ? AppColors.energyMid
            : AppColors.energyLow;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(roomName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios,
              color: AppColors.textPrimary, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz,
                color: AppColors.textSecondary),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding:
            const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            const Gap(12),

            // Gauge Card
            Container(
              padding: const EdgeInsets.symmetric(
                  vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.cardBorder),
              ),
              child: Column(children: [
                _SemiCircleGauge(
                  percent: percent,
                  statusColor: statusColor,
                ),
                const Gap(16),
                Text(status,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  )),
              ]),
            ),

            const Gap(16),

            // Stats
            Row(children: [
              Expanded(child: _InfoCard(
                label: 'Current',
                value:
                    '${currentKw.toStringAsFixed(1)} kW',
                color: AppColors.primary,
              )),
              const Gap(12),
              Expanded(child: _InfoCard(
                label: 'Today',
                value:
                    '${todayKwh.toStringAsFixed(0)} kWh',
                color: AppColors.primary,
              )),
            ]),
            const Gap(12),
            Row(children: [
              Expanded(child: _InfoCard(
                label: 'Devices',
                value: '$deviceCount',
                color: AppColors.textPrimary,
              )),
              const Gap(12),
              Expanded(child: _InfoCard(
                label: 'Status',
                value: status,
                color: statusColor,
              )),
            ]),

            const Gap(24),

            Text('Hourly Usage',
                style: AppTextStyles.titleLarge),
            const Gap(16),

            Container(
              height: 180,
              padding: const EdgeInsets.fromLTRB(
                  8, 16, 16, 8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.circular(16),
                border: Border.all(
                    color: AppColors.cardBorder),
              ),
              child: BarChart(
                BarChartData(
                  alignment:
                      BarChartAlignment.spaceAround,
                  maxY: 6,
                  barTouchData:
                      BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(
                          showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(
                          showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(
                          showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value,
                            meta) {
                          const hours = [
                            '8', '9', '10', '11',
                            '12', '1', '2', '3',
                            '4', '5',
                          ];
                          final i = value.toInt();
                          if (i < 0 ||
                              i >= hours.length) {
                            return const SizedBox();
                          }
                          return Text(hours[i],
                            style: const TextStyle(
                              fontSize: 10,
                              color:
                                  AppColors.textMuted,
                            ));
                        },
                      ),
                    ),
                  ),
                  gridData:
                      const FlGridData(show: false),
                  borderData:
                      FlBorderData(show: false),
                  barGroups:
                      _hourlyData(percent),
                ),
              ),
            ),
            const Gap(30),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _hourlyData(
      double percent) {
    final values = [
      1.2, 1.8, 2.5, 3.1, 4.2,
      3.8, 4.5, 5.1, 4.8, 3.9
    ];
    return List.generate(values.length, (i) {
      final y = values[i] * percent / 0.88;
      final color = y >= 4.0
          ? AppColors.energyHigh
          : y >= 2.5
              ? AppColors.energyMid
              : AppColors.energyLow;
      return BarChartGroupData(x: i, barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 14,
          borderRadius: BorderRadius.circular(4),
        ),
      ]);
    });
  }
}

// ── Semi Circle Gauge ─────────────────────────────────────────────────────────

class _SemiCircleGauge extends StatelessWidget {
  const _SemiCircleGauge({
    required this.percent,
    required this.statusColor,
  });
  final double percent;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: CustomPaint(
        painter: _GaugePainter(
          percent: percent,
          color: statusColor,
        ),
        child: Center(
          child: Padding(
            padding:
                const EdgeInsets.only(top: 60),
            child: Text(
              '${(percent * 100).toInt()}%',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: statusColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.percent,
    required this.color,
  });
  final double percent;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.85;
    final radius = size.width * 0.38;

    final trackPaint = Paint()
      ..color = AppColors.surfaceVariant
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const startAngle = 3.14159;
    const sweepFull = 3.14159;

    canvas.drawArc(
      Rect.fromCircle(
          center: Offset(cx, cy), radius: radius),
      startAngle, sweepFull, false, trackPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(
          center: Offset(cx, cy), radius: radius),
      startAngle,
      sweepFull * percent,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.percent != percent || old.color != color;
}

// ── Info Card ─────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(label,
              style: AppTextStyles.labelSmall),
          const Gap(6),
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