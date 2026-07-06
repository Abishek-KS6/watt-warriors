import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/alerts_provider.dart';

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertsStreamProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  20, 16, 20, 0),
              child: Row(children: [
                const Text('Alerts',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  )),
                const Spacer(),
                alertsAsync.when(
                  data: (alerts) {
                    final newCount = alerts
                        .where((a) =>
                            a['resolved'] == false)
                        .length;
                    if (newCount == 0)
                      return const SizedBox();
                    return Container(
                      padding:
                          const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red
                            .withOpacity(0.2),
                        borderRadius:
                            BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.red),
                      ),
                      child: Text('$newCount new',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        )),
                    );
                  },
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),
              ]),
            ),

            const SizedBox(height: 20),

            // ── Alert List ───────────────────────────
            Expanded(
              child: alertsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: Color(0xFF00D4FF)),
                ),
                error: (e, _) =>
                    _buildStaticList(),
                data: (alerts) => alerts.isEmpty
                    ? _buildStaticList()
                    : _buildAlertList(alerts),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertList(
      List<Map<String, dynamic>> alerts) {
    // Separate today vs older
    final now = DateTime.now();
    final today = alerts.where((a) {
      final ts = a['timestamp'];
      if (ts == null) return true;
      final dt = (ts as dynamic).toDate();
      return dt.day == now.day &&
          dt.month == now.month &&
          dt.year == now.year;
    }).toList();

    final older = alerts.where((a) {
      final ts = a['timestamp'];
      if (ts == null) return false;
      final dt = (ts as dynamic).toDate();
      return !(dt.day == now.day &&
          dt.month == now.month &&
          dt.year == now.year);
    }).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(
          horizontal: 20),
      children: [
        if (today.isNotEmpty) ...[
          const Text('TODAY',
            style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
                letterSpacing: 1)),
          const SizedBox(height: 10),
          ...today.map((a) => _alertTile(a)),
          const SizedBox(height: 20),
        ],
        if (older.isNotEmpty) ...[
          const Text('EARLIER',
            style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
                letterSpacing: 1)),
          const SizedBox(height: 10),
          ...older.map((a) => _alertTile(a)),
        ],
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _alertTile(Map<String, dynamic> alert) {
    final severity =
        alert['severity'] ?? 'info';
    final color = severity == 'critical'
        ? Colors.red
        : severity == 'warning'
            ? const Color(0xFFFFAA00)
            : const Color(0xFF44CC88);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF1A1A1A),
            padding: const EdgeInsets.fromLTRB(
                20, 16, 16, 16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(
                      alert['title'] ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: color,
                      )),
                  ),
                  if (alert['resolved'] == false)
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                ]),
                const SizedBox(height: 4),
                Text(
                  alert['subtitle'] ?? '',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  )),
              ],
            ),
          ),
          Positioned(
            left: 0, top: 0, bottom: 0,
            child: Container(
                width: 4, color: color),
          ),
        ]),
      ),
    );
  }

  Widget _buildStaticList() {
    final alerts = [
      {
        'title': 'Lab 301 overconsumption',
        'subtitle': '88% threshold · 9:30 AM',
        'severity': 'critical',
        'resolved': false,
        'today': true,
      },
      {
        'title': 'Hall B approaching limit',
        'subtitle': '65% usage · 8:45 AM',
        'severity': 'warning',
        'resolved': false,
        'today': true,
      },
      {
        'title': 'Lab 205 normalized',
        'subtitle': 'Back to normal · 8:00 AM',
        'severity': 'info',
        'resolved': true,
        'today': true,
      },
      {
        'title': 'Server Room spike',
        'subtitle': 'Peak load · 11:20 PM',
        'severity': 'critical',
        'resolved': false,
        'today': false,
      },
      {
        'title': 'Canteen high usage',
        'subtitle': 'Lunch peak · 1:00 PM',
        'severity': 'warning',
        'resolved': false,
        'today': false,
      },
    ];

    final today =
        alerts.where((a) => a['today'] == true)
            .toList();
    final older =
        alerts.where((a) => a['today'] == false)
            .toList();

    return ListView(
      padding: const EdgeInsets.symmetric(
          horizontal: 20),
      children: [
        const Text('TODAY',
          style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
              letterSpacing: 1)),
        const SizedBox(height: 10),
        ...today.map((a) => _alertTile(a)),
        const SizedBox(height: 20),
        const Text('YESTERDAY',
          style: TextStyle(
              fontSize: 11,
              color: Colors.grey,
              letterSpacing: 1)),
        const SizedBox(height: 10),
        ...older.map((a) => _alertTile(a)),
        const SizedBox(height: 30),
      ],
    );
  }
}