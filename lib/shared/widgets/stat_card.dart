import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.valueColor = AppColors.primary,
    this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final Color valueColor;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text(label, style: AppTextStyles.labelSmall),
              if (icon != null) ...[
                const Spacer(),
                Icon(icon, size: 14, color: AppColors.textMuted),
              ],
            ]),
            const Gap(8),
            Text(value,
              style: AppTextStyles.statValue.copyWith(color: valueColor),
            ),
          ],
        ),
      ),
    );
  }
}