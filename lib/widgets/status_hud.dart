import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/rock_activity.dart';
import '../models/rock_state.dart';
import '../models/shop_item.dart';

/// 상단 상태 — 돌기분·활동·영양제·활동 아이콘
class StatusHud extends StatelessWidget {
  const StatusHud({
    super.key,
    required this.state,
    required this.nutrientCount,
    required this.onUseNutrient,
    required this.onActivity,
    this.activityEnabled = true,
    this.feedbackMessage,
  });

  final RockState state;
  final int nutrientCount;
  final VoidCallback onUseNutrient;
  final ValueChanged<RockActivity> onActivity;
  final bool activityEnabled;
  final String? feedbackMessage;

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
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLg),
        border: Border.all(color: AppColors.scarletLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (feedbackMessage != null) ...[
            Text(
              feedbackMessage!,
              style: AppTextStyles.caption.copyWith(color: AppColors.scarlet),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          IntrinsicHeight(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatBlock(
                      label: '돌기분',
                      value: '${state.moodPercent.round()}%',
                      subLabel: _moodLabel(state),
                      valueColor: moodColor,
                      progress: state.moodPercent / 100,
                      progressColor: moodColor,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final activity in RockActivity.values)
                          _ActivityIconButton(
                            activity: activity,
                            enabled: activityEnabled,
                            onPressed: () => onActivity(activity),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                color: AppColors.scarletLight,
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              ),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    const SizedBox(width: AppSpacing.xs),
                    _NutrientButton(
                      count: nutrientCount,
                      onTap: nutrientCount > 0 ? onUseNutrient : null,
                    ),
                  ],
                ),
              ),
            ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NutrientButton extends StatelessWidget {
  const _NutrientButton({
    required this.count,
    this.onTap,
  });

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;

    return Material(
      color: enabled
          ? AppColors.scarletLight.withValues(alpha: 0.5)
          : AppColors.scarletLight.withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        child: Container(
          width: 52,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
            border: Border.all(
              color: enabled ? AppColors.scarlet : AppColors.scarletLight,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                ShopItem.nutrient.icon,
                size: 22,
                color: enabled ? AppColors.scarlet : AppColors.textSecondary,
              ),
              const SizedBox(height: 2),
              Text(
                '$count',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: enabled ? AppColors.scarletDark : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityIconButton extends StatelessWidget {
  const _ActivityIconButton({
    required this.activity,
    required this.enabled,
    required this.onPressed,
  });

  final RockActivity activity;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled
          ? AppColors.white
          : AppColors.scarletLight.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Icon(
            activity.icon,
            size: 22,
            color: enabled ? AppColors.scarlet : AppColors.textSecondary,
          ),
        ),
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
