import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';
import '../models/rock_activity.dart';

/// 4가지 돌돌보기 활동 버튼
class ActivityPanel extends StatelessWidget {
  const ActivityPanel({
    super.key,
    required this.enabled,
    required this.onActivity,
    this.feedbackMessage,
  });

  final bool enabled;
  final ValueChanged<RockActivity> onActivity;
  final String? feedbackMessage;

  @override
  Widget build(BuildContext context) {
    return Column(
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
        Row(
          children: [
            for (final activity in RockActivity.values) ...[
              Expanded(
                child: _ActivityButton(
                  activity: activity,
                  enabled: enabled,
                  onPressed: () => onActivity(activity),
                ),
              ),
              if (activity != RockActivity.values.last)
                const SizedBox(width: AppSpacing.sm),
            ],
          ],
        ),
      ],
    );
  }
}

class _ActivityButton extends StatelessWidget {
  const _ActivityButton({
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
      color: enabled ? AppColors.white : AppColors.scarletLight.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
      child: InkWell(
        onTap: enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.borderRadius),
            border: Border.all(
              color: enabled ? AppColors.scarlet : AppColors.scarletLight,
            ),
          ),
          child: Column(
            children: [
              Icon(
                activity.icon,
                color: enabled ? AppColors.scarlet : AppColors.textSecondary,
                size: 22,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                activity.label,
                style: AppTextStyles.caption.copyWith(
                  color: enabled ? AppColors.scarletDark : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
