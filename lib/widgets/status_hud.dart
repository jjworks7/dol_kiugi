import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/rock_state.dart';

/// 상단 상태 표시 — 돌기분·활동 수치
class StatusHud extends StatelessWidget {
  const StatusHud({super.key, required this.state});

  final RockState state;

  Color _moodColor(double percent) {
    if (percent >= 80) return AppColors.moodHigh;
    if (percent >= 50) return AppColors.moodMid;
    return AppColors.moodLow;
  }

  String _moodLabel(RockState state) {
    if (!state.isAlive) return '휴면';
    if (state.isPeakCondition) return '최상';
    if (state.isGrumpy) return '굳음';
    return '보통';
  }

  @override
  Widget build(BuildContext context) {
    final moodColor = _moodColor(state.moodPercent);

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
        border: Border.all(color: AppColors.scarletLight),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatBlock(
              label: '돌기분',
              value: '${state.moodPercent.round()}%',
              subLabel: _moodLabel(state),
              valueColor: moodColor,
              progress: state.moodPercent / 100,
              progressColor: moodColor,
            ),
          ),
          Container(
            width: 1,
            height: 48,
            color: AppColors.scarletLight,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          ),
          Expanded(
            child: _StatBlock(
              label: '활동',
              value: '${state.activityPoints}/${state.maxActivityPoints}',
              subLabel: state.activityPoints > 0 ? '가능' : '소진',
              valueColor: state.activityPoints > 0
                  ? AppColors.scarlet
                  : AppColors.moodLow,
              progress: state.activityPoints / state.maxActivityPoints,
              progressColor: AppColors.scarlet,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    required this.value,
    required this.subLabel,
    required this.valueColor,
    required this.progress,
    required this.progressColor,
  });

  final String label;
  final String value;
  final String subLabel;
  final Color valueColor;
  final double progress;
  final Color progressColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.hudLabel),
        const SizedBox(height: AppSpacing.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: AppTextStyles.hudValue.copyWith(color: valueColor),
            ),
            const SizedBox(width: AppSpacing.xs),
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(subLabel, style: AppTextStyles.caption),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: AppColors.scarletLight,
            color: progressColor,
          ),
        ),
      ],
    );
  }
}
