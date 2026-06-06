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
}

extension ItemKindBag on ItemKind {
  BagTab get bagTab => switch (this) {
        ItemKind.decor => BagTab.decor,
        ItemKind.consumable => BagTab.consumable,
        ItemKind.hat => BagTab.hat,
        ItemKind.weapon => BagTab.weapon,
        ItemKind.oreShard || ItemKind.gem || ItemKind.mbtiLetter => BagTab.material,
      };

  bool get usesStackUnit => switch (this) {
        ItemKind.oreShard ||
        ItemKind.gem ||
        ItemKind.mbtiLetter ||
        ItemKind.consumable =>
          true,
        _ => false,
      };

  int get maxStackSize =>
      usesStackUnit ? GameBalance.itemStackUnit : 1;
}

/// 인벤토리 한 칸(스택) 데이터
class InventoryEntry {
  const InventoryEntry({
    required this.kind,
    this.key,
    this.quantity = 1,
  });

  final ItemKind kind;
  final String? key;
  final int quantity;

  String get displayName => switch (kind) {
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

  String get stackKey => '${kind.name}:${key ?? ''}';

  bool canStackWith(InventoryEntry other) =>
      kind == other.kind && key == other.key;

  InventoryEntry copyWith({int? quantity}) {
    return InventoryEntry(
      kind: kind,
      key: key,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() => {
        'kind': kind.name,
        'key': key,
        'quantity': quantity,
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
    return InventoryEntry(
      kind: kind,
      key: key,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}
