import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_text_styles.dart';

/// Firebase 미연결 시 상단 안내
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      color: AppColors.offlineBanner,
      child: Column(
        children: [
          Text(
            '오프라인 모드 — 데이터는 이 기기(브라우저)에 저장됩니다',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.offlineBannerText,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            reason,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.offlineBannerText,
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
