import 'dart:math';

import 'package:flutter/material.dart';

import '../core/constants/game_balance.dart';

/// 온전한 보석 10종 — 색상은 나중에 아트로 교체 가능
enum GemType {
  silver,
  gold,
  opal,
  amethyst,
  emerald,
  topaz,
  aquamarine,
  garnet,
  blackObsidian,
  hessonite;

  String get id => name;

  String get label => switch (this) {
        silver => '은',
        gold => '금',
        opal => '오팔',
        amethyst => '자수정',
        emerald => '에메랄드',
        topaz => '토파즈',
        aquamarine => '아쿠아마린',
        garnet => '가넷',
        blackObsidian => '흑수정',
        hessonite => '해소나이트',
      };

  Color get rockColor => switch (this) {
        silver => const Color(0xFFC0C0C0),
        gold => const Color(0xFFFFD54F),
        opal => const Color(0xFFE1BEE7),
        amethyst => const Color(0xFF9C27B0),
        emerald => const Color(0xFF4CAF50),
        topaz => const Color(0xFFFFB300),
        aquamarine => const Color(0xFF4DD0E1),
        garnet => const Color(0xFFD32F2F),
        blackObsidian => const Color(0xFF424242),
        hessonite => const Color(0xFFFF7043),
      };

  /// 탐사 시 80% 확률 풀 (오팔 제외)
  static const List<GemType> commonExpeditionOres = [
    silver,
    gold,
    amethyst,
    emerald,
    topaz,
    aquamarine,
    garnet,
    blackObsidian,
    hessonite,
  ];

  /// 탐사 시 20% 확률 풀
  static const List<GemType> rareExpeditionOres = [
    opal,
    garnet,
  ];

  static GemType rollExpeditionOre(Random random) {
    if (random.nextInt(100) < GameBalance.expeditionCommonOreChancePercent) {
      return commonExpeditionOres[random.nextInt(commonExpeditionOres.length)];
    }
    return rareExpeditionOres[random.nextInt(rareExpeditionOres.length)];
  }

  static GemType? fromId(String? id) {
    if (id == null) return null;
    for (final gem in GemType.values) {
      if (gem.id == id) return gem;
    }
    return null;
  }
}
