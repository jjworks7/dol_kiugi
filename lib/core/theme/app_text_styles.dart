import 'package:flutter/material.dart';

import 'app_colors.dart';

/// 글꼴 스타일 — 픽셀 폰트 파일 추가 후 [pixelFontFamily]만 교체하면 됩니다.
abstract final class AppTextStyles {
  static const String? pixelFontFamily = null;

  static TextStyle _base({
    required double size,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.textPrimary,
    double? height,
  }) {
    return TextStyle(
      fontFamily: pixelFontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: pixelFontFamily == null ? 0.5 : 0,
    );
  }

  static TextStyle get title => _base(size: 20, weight: FontWeight.w700);

  static TextStyle get subtitle => _base(size: 16);

  static TextStyle get body => _base(size: 14, weight: FontWeight.w500);

  static TextStyle get caption => _base(
        size: 12,
        weight: FontWeight.w500,
        color: AppColors.textSecondary,
      );

  static TextStyle get hudValue => _base(size: 18, weight: FontWeight.w700);

  static TextStyle get hudLabel => _base(
        size: 11,
        weight: FontWeight.w600,
        color: AppColors.textSecondary,
      );
}
