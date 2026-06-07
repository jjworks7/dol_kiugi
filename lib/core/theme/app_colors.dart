import 'package:flutter/material.dart';

/// 게임 전체 색상 — 나중에 이 파일만 수정하면 테마가 바뀝니다.
abstract final class AppColors {
  static const Color white = Color(0xFFFFFFFF);
  static const Color scarletWhite = Color(0xFFFFF5F5);
  static const Color scarlet = Color(0xFFC41E3A);
  static const Color scarletDark = Color(0xFF8B1529);
  static const Color scarletLight = Color(0xFFFFE4E8);

  static const Color textPrimary = Color(0xFF2D2D2D);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textOnScarlet = Color(0xFFFFFFFF);

  static const Color moodHigh = Color(0xFF4CAF50);
  static const Color moodMid = Color(0xFFFFB300);
  static const Color moodLow = Color(0xFFE53935);

  static const Color roomFloor = Color(0xFFE8D5C4);
  static const Color roomWall = Color(0xFFF5EDE4);
  static const Color rockBody = Color(0xFF9E9E9E);
  static const Color rockShadow = Color(0xFF757575);

  static const Color offlineBanner = Color(0xFFFFF3E0);
  static const Color offlineBannerText = Color(0xFFE65100);

  static const Color menuBorder = Color(0xFF4A4A4A);
  static const Color menuBg = Color(0xFFFAFAFA);
}
