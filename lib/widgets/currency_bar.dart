import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

/// 돌멩이·다이아 재화 표시
class CurrencyBar extends StatelessWidget {
  const CurrencyBar({
    super.key,
    required this.pebbles,
    required this.diamonds,
  });

  final int pebbles;
  final int diamonds;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Chip(
          icon: Icons.circle,
          iconColor: AppColors.rockBody,
          label: '$pebbles',
          tooltip: '돌멩이',
        ),
        const SizedBox(width: AppSpacing.sm),
        _Chip(
          icon: Icons.diamond_rounded,
          iconColor: AppColors.scarlet,
          label: '$diamonds',
          tooltip: '다이아',
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.tooltip,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.scarletLight.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
