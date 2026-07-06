import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../../shared/widgets/usage_bar.dart';
import '../../alerts/presentation/alerts_screen.dart';
import '../../analytics/presentation/analytics_screen.dart';
import '../../heatmap/presentation/heatmap_screen.dart';
import '../../room_detail/presentation/room_detail_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../leaderboard/presentation/leaderboard_screen.dart';
import '../../report/presentation/report_screen.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final _screens = const [
    _DashboardBody(),
    HeatmapScreen(),
    AlertsScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
    LeaderboardScreen(),

  ];

  @override
  Widget build(BuildContext context) {
    final int safeIndex = (_currentIndex >= 0 && _currentIndex < _screens.length)
        ? _currentIndex
        : 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _screens[safeIndex],
      bottomNavigationBar: _BottomNav(
        currentIndex: safeIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// ── Bottom Navigation ────────────────────────────────────────────────────────

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex, required this.onTap});
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.dashboard_outlined, Icons.dashboard, 'Home'),
      (Icons.map_outlined, Icons.map, 'Heatmap'),
      (Icons.notifications_outlined, Icons.notifications, 'Alerts'),
      (Icons.bar_chart_outlined, Icons.bar_chart, 'Analytics'),
      (Icons.settings_outlined, Icons.settings, 'Settings'),
      (Icons.emoji_events_outlined, Icons.emoji_events, 'Ranks'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(items.length, (i) {
              final selected = currentIndex == i;
              final item = items[i];
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected ? item.$2 : item.$1,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textMuted,
                        size: 22,
                      ),
                      const Gap(3),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontSize: 10,
                          color: selected
                              ? AppColors.primary
                              : AppColors.textMuted,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Dashboard Body ───────────────────────────────────────────────────────────

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(campusStatsProvider);
    final roomsAsync = ref.watch(topRoomsProvider);
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // App Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Dashboard',
                          style: AppTextStyles.headlineMedium),
                      const Gap(2),
                      Text('Today — Live Usage',
                          style: AppTextStyles.bodyMedium),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(
                        builder: (_) => const ReportScreen())),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Icon(Icons.picture_as_pdf_outlined,
                          color: AppColors.textSecondary, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: Gap(20)),

          // Stats Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: statsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => _statsGrid('842', '6,734', '18', '3'),
                data: (s) => _statsGrid(
                  s['totalKwh']?.toString() ?? '—',
                  s['totalCostInr']?.toString() ?? '—',
                  s['activeRooms']?.toString() ?? '—',
                  s['alertCount']?.toString() ?? '—',
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: Gap(24)),

          // Top Consuming Rooms
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Top Consuming Rooms',
                      style: AppTextStyles.titleLarge),
                  const Gap(16),
                  roomsAsync.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => _defaultRooms(context),
                    data: (rooms) => rooms.isEmpty
                        ? _defaultRooms(context)
                        : Column(
                            children: rooms
                                .map((room) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: _RoomCard(
                                        name: room['name'] ?? room['id'],
                                        percent: (room['usagePercent'] ?? 0.0)
                                            .toDouble(),
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => RoomDetailScreen(
                                                roomId: room['id']),
                                          ),
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: Gap(30)),
        ],
      ),
    );
  }
  Widget _statsGrid(
      String kwh, String cost, String rooms, String alerts) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        StatCard(label: 'Total (kWh)', value: kwh,
            valueColor: AppColors.primary, icon: Icons.electric_bolt),
        StatCard(label: 'Cost (₹)', value: cost,
            valueColor: AppColors.secondary, icon: Icons.currency_rupee),
        StatCard(label: 'Active Rooms', value: rooms,
            valueColor: AppColors.energyLow, icon: Icons.meeting_room_outlined),
        StatCard(label: 'Alerts', value: alerts,
            valueColor: AppColors.energyHigh, icon: Icons.warning_amber_outlined),
      ],
    );
  }

  Widget _defaultRooms(BuildContext context) {
    return Column(children: [
      _RoomCard(
        name: 'Lab 301', percent: 0.88,
        onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => const RoomDetailScreen(roomId: 'lab_301'))),
      ),
      const Gap(8),
      _RoomCard(
        name: 'Hall B', percent: 0.65,
        onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => const RoomDetailScreen(roomId: 'hall_b'))),
      ),
      const Gap(8),
      _RoomCard(
        name: 'Library', percent: 0.40,
        onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => const RoomDetailScreen(roomId: 'library'))),
      ),
    ]);
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({
    required this.name,
    required this.percent,
    this.onTap,
  });
  final String name;
  final double percent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: UsageBar(label: name, percent: percent),
      ),
    );
  }
}