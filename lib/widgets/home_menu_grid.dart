import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

/// 홈 하단 5×2 메뉴
class HomeMenuGrid extends StatelessWidget {
  const HomeMenuGrid({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const _items = [
    (label: '홈', icon: Icons.home_rounded),
    (label: '탐사', icon: Icons.explore_rounded),
    (label: '아이템', icon: Icons.backpack_rounded),
    (label: '가공', icon: Icons.hardware_rounded),
    (label: '베틀', icon: Icons.sports_martial_arts_rounded),
    (label: '상점', icon: Icons.store_outlined),
    (label: '보관함', icon: Icons.inventory_2_outlined),
    (label: '랭킹', icon: Icons.leaderboard_outlined),
    (label: '출석', icon: Icons.calendar_today_outlined),
    (label: '퀘스트', icon: Icons.assignment_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.md,
      ),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.menuBg,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
        border: Border.all(color: AppColors.menuBorder, width: 1.5),
      ),
      child: Column(
        children: [
          for (var row = 0; row < 2; row++)
            Padding(
              padding: EdgeInsets.only(bottom: row == 0 ? AppSpacing.xs : 0),
              child: Row(
                children: [
                  for (var col = 0; col < 5; col++) ...[
                    Expanded(
                      child: _MenuCell(
                        label: _items[row * 5 + col].label,
                        icon: _items[row * 5 + col].icon,
                        selected: selectedIndex == row * 5 + col,
                        onTap: () => onSelect(row * 5 + col),
                      ),
                    ),
                    if (col < 4) const SizedBox(width: AppSpacing.xs),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MenuCell extends StatelessWidget {
  const _MenuCell({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.scarlet : AppColors.textPrimary;

    return Material(
      color: selected
          ? AppColors.scarletLight.withValues(alpha: 0.55)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
