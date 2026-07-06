import 'package:flutter/material.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  final _departments = const [
    _Dept('CS Department',    -18, 320, 1),
    _Dept('Library',          -12, 210, 2),
    _Dept('Admin Block',       -9, 180, 3),
    _Dept('Mech Dept',         -4,  90, 4),
    _Dept('Canteen',           2,  -20, 5),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Header ──────────────────────────────────────
            const Text('Efficiency Rank',
              style: TextStyle(fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white)),
            const SizedBox(height: 4),
            const Text('Most Energy Efficient — This Week',
              style: TextStyle(fontSize: 13,
                color: Colors.grey)),
            const SizedBox(height: 24),

            // ── Top 3 Podium ─────────────────────────────────
            _Podium(departments: _departments.take(3).toList()),
            const SizedBox(height: 24),

            // ── Full List ────────────────────────────────────
            ..._departments.asMap().entries.map((e) =>
              _DeptCard(dept: e.value)),
          ],
        ),
      ),
    );
  }
}

// ── Podium ────────────────────────────────────────────────────────────────────

class _Podium extends StatelessWidget {
  const _Podium({required this.departments});
  final List<_Dept> departments;

  @override
  Widget build(BuildContext context) {
    if (departments.length < 3) return const SizedBox();
    final first  = departments[0];
    final second = departments[1];
    final third  = departments[2];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // 2nd place
        Expanded(child: _PodiumColumn(
          dept: second, height: 100,
          medalColor: const Color(0xFFB0B0B0),
        )),
        const SizedBox(width: 8),
        // 1st place
        Expanded(child: _PodiumColumn(
          dept: first, height: 130,
          medalColor: const Color(0xFFFFD700),
          isFirst: true,
        )),
        const SizedBox(width: 8),
        // 3rd place
        Expanded(child: _PodiumColumn(
          dept: third, height: 80,
          medalColor: const Color(0xFFCD7F32),
        )),
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.dept,
    required this.height,
    required this.medalColor,
    this.isFirst = false,
  });
  final _Dept dept;
  final double height;
  final Color medalColor;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (isFirst)
          const Text('👑', style: TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(dept.name.split(' ').first,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11, color: Colors.white,
            fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        _badge(dept.percent, medalColor),
        const SizedBox(height: 8),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: medalColor.withOpacity(0.15),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
            border: Border.all(
                color: medalColor.withOpacity(0.4)),
          ),
          child: Center(
            child: Text('${dept.rank}',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: medalColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _badge(int percent, Color color) {
    final isPositive = percent > 0;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (isPositive
            ? Colors.red
            : const Color(0xFF44CC88)).withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '${isPositive ? '+' : ''}$percent%',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isPositive
              ? Colors.red
              : const Color(0xFF44CC88),
        ),
      ),
    );
  }
}

// ── Dept Card ─────────────────────────────────────────────────────────────────

class _DeptCard extends StatelessWidget {
  const _DeptCard({required this.dept});
  final _Dept dept;

  Color get _rankColor {
    switch (dept.rank) {
      case 1: return const Color(0xFFFFD700);
      case 2: return const Color(0xFFB0B0B0);
      case 3: return const Color(0xFFCD7F32);
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPositive = dept.percent > 0;
    final badgeColor = isPositive
        ? Colors.red
        : const Color(0xFF44CC88);
    final savedText = isPositive
        ? '${dept.saved.abs()} kWh wasted'
        : '${dept.saved.abs()} kWh saved';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2E2E2E)),
        ),
        child: Row(children: [
          // Rank
          SizedBox(
            width: 32,
            child: Text('${dept.rank}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _rankColor,
              ),
            ),
          ),
          const SizedBox(width: 4),
          // Medal for top 3
          if (dept.rank <= 3)
            Text(
              dept.rank == 1 ? '🥇'
                  : dept.rank == 2 ? '🥈' : '🥉',
              style: const TextStyle(fontSize: 20),
            )
          else
            const SizedBox(width: 24),
          const SizedBox(width: 10),
          // Name + saved
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dept.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(savedText,
                  style: const TextStyle(
                    fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${isPositive ? '+' : ''}${dept.percent}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: badgeColor,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Data Model ────────────────────────────────────────────────────────────────

class _Dept {
  const _Dept(this.name, this.percent, this.saved, this.rank);
  final String name;
  final int percent;
  final int saved;
  final int rank;
}