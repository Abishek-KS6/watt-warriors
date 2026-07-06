import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class UsageBar extends StatelessWidget {
  const UsageBar({
    super.key,
    required this.label,
    required this.percent,   // 0.0 to 1.0
  });

  final String label;
  final double percent;

  Color get _barColor {
    if (percent >= 0.75) return AppColors.energyHigh;
    if (percent >= 0.50) return AppColors.energyMid;
    return AppColors.energyLow;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(
          flex: 3,
          child: Text(label, style: AppTextStyles.bodyMedium),
        ),
        Expanded(
          flex: 5,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation(_barColor),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 36,
          child: Text(
            '${(percent * 100).toInt()}%',
            style: AppTextStyles.labelSmall.copyWith(color: _barColor),
            textAlign: TextAlign.right,
          ),
        ),
      ]),
    );
  }
}