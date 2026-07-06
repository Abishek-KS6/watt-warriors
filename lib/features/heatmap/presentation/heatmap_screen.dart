import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../room_detail/presentation/room_detail_screen.dart';

class HeatmapScreen extends StatefulWidget {
  const HeatmapScreen({super.key});

  @override
  State<HeatmapScreen> createState() => _HeatmapScreenState();
}

class _HeatmapScreenState extends State<HeatmapScreen> {
  String _selectedBlock = 'Block A';
  final _blocks = ['Block A', 'Block B', 'Block C'];

  // Room data: name, usage percent
  final Map<String, List<_FloorData>> _floorData = {
    'Block A': [
      _FloorData(
        floor: 'Floor 3',
        rooms: [
          _RoomData('301', 0.88),
          _RoomData('302', 0.72),
          _RoomData('303', 0.35),
          _RoomData('304', 0.28),
          _RoomData('305', 0.91),
          _RoomData('306', 0.45),
          _RoomData('307', 0.61),
          _RoomData('---', -1),
        ],
      ),
      _FloorData(
        floor: 'Floor 2',
        rooms: [
          _RoomData('201', 0.30),
          _RoomData('202', 0.42),
          _RoomData('203', 0.78),
          _RoomData('204', 0.85),
          _RoomData('205', 0.22),
          _RoomData('206', 0.55),
          _RoomData('207', 0.67),
          _RoomData('208', 0.39),
        ],
      ),
    ],
    'Block B': [
      _FloorData(
        floor: 'Floor 2',
        rooms: [
          _RoomData('B201', 0.55),
          _RoomData('B202', 0.33),
          _RoomData('B203', 0.80),
          _RoomData('B204', 0.44),
        ],
      ),
    ],
    'Block C': [
      _FloorData(
        floor: 'Floor 1',
        rooms: [
          _RoomData('C101', 0.20),
          _RoomData('C102', 0.60),
          _RoomData('C103', 0.75),
          _RoomData('C104', 0.90),
        ],
      ),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final floors = _floorData[_selectedBlock] ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(children: [
                Text('Floor Heatmap', style: AppTextStyles.headlineMedium),
                const Spacer(),
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: const Icon(Icons.tune,
                      color: AppColors.textSecondary, size: 20),
                ),
              ]),
            ),

            const Gap(16),

            // ── Block Selector ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: _blocks.map((block) {
                    final selected = _selectedBlock == block;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedBlock = block),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.all(4),
                          padding:
                              const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            block,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.black
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const Gap(20),

            // ── Floor Grids ──────────────────────────────────────
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: floors.length,
                separatorBuilder: (_, __) => const Gap(20),
                itemBuilder: (_, i) => _FloorSection(
                  floorData: floors[i],
                  onRoomTap: (roomId) => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RoomDetailScreen(roomId: roomId),
                    ),
                  ),
                ),
              ),
            ),

            // ── Legend ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                    top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendItem(color: AppColors.energyHigh,  label: 'High'),
                  const Gap(24),
                  _LegendItem(color: AppColors.energyMid,   label: 'Mid'),
                  const Gap(24),
                  _LegendItem(color: AppColors.energyLow,   label: 'Low'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Floor Section ─────────────────────────────────────────────────────────────

class _FloorSection extends StatelessWidget {
  const _FloorSection({
    required this.floorData,
    required this.onRoomTap,
  });
  final _FloorData floorData;
  final ValueChanged<String> onRoomTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(floorData.floor, style: AppTextStyles.bodyMedium),
        const Gap(10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.4,
          ),
          itemCount: floorData.rooms.length,
          itemBuilder: (_, i) {
            final room = floorData.rooms[i];
            return _RoomCell(
              room: room,
              onTap: room.percent >= 0
                  ? () => onRoomTap(room.name)
                  : null,
            );
          },
        ),
      ],
    );
  }
}

// ── Room Cell ─────────────────────────────────────────────────────────────────

class _RoomCell extends StatelessWidget {
  const _RoomCell({required this.room, this.onTap});
  final _RoomData room;
  final VoidCallback? onTap;

  Color get _bgColor {
    if (room.percent < 0) return AppColors.surfaceVariant;
    if (room.percent >= 0.75) return AppColors.energyHigh.withOpacity(0.25);
    if (room.percent >= 0.50) return AppColors.energyMid.withOpacity(0.25);
    return AppColors.energyLow.withOpacity(0.25);
  }

  Color get _textColor {
    if (room.percent < 0) return AppColors.textMuted;
    if (room.percent >= 0.75) return AppColors.energyHigh;
    if (room.percent >= 0.50) return AppColors.energyMid;
    return AppColors.energyLow;
  }

  Color get _borderColor {
    if (room.percent < 0) return AppColors.cardBorder;
    if (room.percent >= 0.75) return AppColors.energyHigh.withOpacity(0.5);
    if (room.percent >= 0.50) return AppColors.energyMid.withOpacity(0.5);
    return AppColors.energyLow.withOpacity(0.5);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _borderColor),
        ),
        child: Center(
          child: Text(
            room.name,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _textColor,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Legend Item ───────────────────────────────────────────────────────────────

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 12, height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const Gap(6),
      Text(label, style: AppTextStyles.bodyMedium),
    ]);
  }
}

// ── Data Models ───────────────────────────────────────────────────────────────

class _RoomData {
  const _RoomData(this.name, this.percent);
  final String name;
  final double percent;
}

class _FloorData {
  const _FloorData({required this.floor, required this.rooms});
  final String floor;
  final List<_RoomData> rooms;
}