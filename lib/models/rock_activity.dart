import 'package:flutter/material.dart';

import 'rock_need.dart';

/// 유저가 누를 수 있는 4가지 돌돌보기 활동
enum RockActivity {
  swim,
  bath,
  dance,
  sunbathe;

  String get label => switch (this) {
        swim => '수영',
        bath => '목욕',
        dance => '춤추기',
        sunbathe => '일광욕',
      };

  /// 활동 성공 시 말풍선에 표시
  String get successMessage => switch (this) {
        swim => '최고의 수영이야!',
        bath => '최고의 목욕이야!',
        dance => '최고의 춤추기야!',
        sunbathe => '최고의 일광욕이야!',
      };

  IconData get icon => switch (this) {
        swim => Icons.pool_rounded,
        bath => Icons.bathtub_rounded,
        dance => Icons.music_note_rounded,
        sunbathe => Icons.wb_sunny_rounded,
      };

  RockNeed get addresses => switch (this) {
        swim => RockNeed.hot,
        bath => RockNeed.dirty,
        dance => RockNeed.bored,
        sunbathe => RockNeed.tired,
      };
}
