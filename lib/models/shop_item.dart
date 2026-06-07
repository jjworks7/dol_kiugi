import 'package:flutter/material.dart';

import '../core/constants/game_balance.dart';

/// 상점에서 판매하는 아이템
enum ShopItem {
  nutrient,
  reviveStone;

  String get name => switch (this) {
        nutrient => '영양제',
        reviveStone => '부활의 돌',
      };

  String get description => switch (this) {
        nutrient => '가방 소비 칸에 보관됩니다. 홈에서 직접 사용하세요.',
        reviveStone => '휴면 상태의 돌을 되살립니다.',
      };

  IconData get icon => switch (this) {
        nutrient => Icons.medical_services_rounded,
        reviveStone => Icons.auto_awesome_rounded,
      };

  int get price => switch (this) {
        nutrient => GameBalance.nutrientPebblesCost,
        reviveStone => GameBalance.reviveDiamondCost,
      };

  bool get usesPebbles => this == nutrient;
  bool get usesDiamonds => this == reviveStone;

  String get priceLabel => switch (this) {
        nutrient => '$price 돌멩이',
        reviveStone => '$price 다이아',
      };
}
