import '../core/constants/game_balance.dart';
import 'gem_type.dart';

/// 가방 탭 분류
enum BagTab {
  decor,
  consumable,
  hat,
  weapon,
  material,
}

/// 인벤토리·보관함 아이템 종류
enum ItemKind {
  oreShard,
  gem,
  mbtiLetter,
  decor,
  consumable,
  hat,
  weapon,
  /// 이벤트·탐사 등 보상 묶음 (보관함 전용)
  rewardBag,
}

/// 보상 가방 종류 키
abstract final class RewardBagKey {
  static const workerExpedition = 'worker_expedition';
}

extension ItemKindBag on ItemKind {
  BagTab get bagTab => switch (this) {
        ItemKind.decor => BagTab.decor,
        ItemKind.consumable => BagTab.consumable,
        ItemKind.hat => BagTab.hat,
        ItemKind.weapon => BagTab.weapon,
        ItemKind.oreShard ||
        ItemKind.gem ||
        ItemKind.mbtiLetter =>
          BagTab.material,
        ItemKind.rewardBag => BagTab.material,
      };

  bool get usesStackUnit => switch (this) {
        ItemKind.oreShard ||
        ItemKind.gem ||
        ItemKind.mbtiLetter ||
        ItemKind.consumable =>
          true,
        _ => false,
      };

  int get maxStackSize => usesStackUnit ? GameBalance.itemStackUnit : 1;
}

/// 수령 미리보기·팝업용 한 줄
class LockerItemLine {
  const LockerItemLine({
    required this.label,
    required this.quantity,
    this.isCurrency = false,
  });

  final String label;
  final int quantity;
  final bool isCurrency;
}

/// 인벤토리 한 칸(스택) 데이터
class InventoryEntry {
  const InventoryEntry({
    required this.kind,
    this.key,
    this.quantity = 1,
    this.contents,
    this.bonusPebbles,
  });

  final ItemKind kind;
  final String? key;
  final int quantity;

  /// 보상 가방 안 아이템 (rewardBag 전용)
  final List<InventoryEntry>? contents;

  /// 보상 가방 안 돌멩이 (rewardBag 전용, 인벤 칸 불필요)
  final int? bonusPebbles;

  bool get isRewardBag => kind == ItemKind.rewardBag;

  String get displayName => switch (kind) {
        ItemKind.rewardBag => _rewardBagLabel(key),
        ItemKind.oreShard =>
          '${GemType.fromId(key)?.label ?? '미분류'} 원석 조각',
        ItemKind.gem => '${GemType.fromId(key)?.label ?? '미분류'} 보석',
        ItemKind.mbtiLetter => '알파벳 $key',
        ItemKind.decor => '돌꾸템',
        ItemKind.consumable => switch (key) {
            'nutrient' => '영양제',
            _ => '소비템',
          },
        ItemKind.hat => '모자',
        ItemKind.weapon => '무기',
      };

  static String _rewardBagLabel(String? bagKey) => switch (bagKey) {
        RewardBagKey.workerExpedition => '일꾼의 가방',
        _ => '보상 가방',
      };

  /// 팝업·전체받기 목록용 상세 줄
  List<LockerItemLine> get detailLines {
    if (!isRewardBag) {
      return [LockerItemLine(label: displayName, quantity: quantity)];
    }
    final lines = <LockerItemLine>[];
    for (final item in contents ?? const <InventoryEntry>[]) {
      lines.add(LockerItemLine(label: item.displayName, quantity: item.quantity));
    }
    final pebbles = bonusPebbles ?? 0;
    if (pebbles > 0) {
      lines.add(
        LockerItemLine(label: '돌멩이', quantity: pebbles, isCurrency: true),
      );
    }
    return lines;
  }

  /// 보상 가방 생성 헬퍼
  factory InventoryEntry.rewardBag({
    required String bagKey,
    required List<InventoryEntry> contents,
    int bonusPebbles = 0,
  }) {
    return InventoryEntry(
      kind: ItemKind.rewardBag,
      key: bagKey,
      quantity: 1,
      contents: List<InventoryEntry>.from(contents),
      bonusPebbles: bonusPebbles > 0 ? bonusPebbles : null,
    );
  }

  String get stackKey => '${kind.name}:${key ?? ''}';

  bool canStackWith(InventoryEntry other) {
    if (isRewardBag || other.isRewardBag) return false;
    return kind == other.kind && key == other.key;
  }

  InventoryEntry copyWith({
    int? quantity,
    List<InventoryEntry>? contents,
    int? bonusPebbles,
    bool clearBonusPebbles = false,
  }) {
    return InventoryEntry(
      kind: kind,
      key: key,
      quantity: quantity ?? this.quantity,
      contents: contents ?? this.contents,
      bonusPebbles:
          clearBonusPebbles ? null : (bonusPebbles ?? this.bonusPebbles),
    );
  }

  Map<String, dynamic> toMap() => {
        'kind': kind.name,
        'key': key,
        'quantity': quantity,
        if (contents != null && contents!.isNotEmpty)
          'contents': contents!.map((e) => e.toMap()).toList(),
        if (bonusPebbles != null && bonusPebbles! > 0)
          'bonusPebbles': bonusPebbles,
      };

  factory InventoryEntry.fromMap(Map<String, dynamic> map) {
    final kind = ItemKind.values.firstWhere(
      (k) => k.name == map['kind'],
      orElse: () => ItemKind.oreShard,
    );
    var key = map['key'] as String?;
    if (kind == ItemKind.oreShard && key == null) {
      key = GemType.silver.id;
    }
    final rawContents = map['contents'] as List<dynamic>?;
    return InventoryEntry(
      kind: kind,
      key: key,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      contents: rawContents
          ?.map((e) => InventoryEntry.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      bonusPebbles: (map['bonusPebbles'] as num?)?.toInt(),
    );
  }
}
