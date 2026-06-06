import '../core/constants/game_balance.dart';
import '../models/inventory_entry.dart';

/// 인벤토리·보관함 아이템 추가/제거 계산
class InventoryLogic {
  const InventoryLogic._();

  static int totalQuantity(List<InventoryEntry> items, ItemKind kind, {String? key}) {
    return items
        .where((e) => e.kind == kind && (key == null || e.key == key))
        .fold(0, (sum, e) => sum + e.quantity);
  }

  /// 획득 아이템은 항상 보관함으로 들어갑니다.
  static ({
    List<InventoryEntry> locker,
    DateTime? lockerStoredAt,
  }) addToLocker({
    required List<InventoryEntry> locker,
    required DateTime? lockerStoredAt,
    required InventoryEntry item,
  }) {
    if (item.quantity <= 0) {
      return (locker: locker, lockerStoredAt: lockerStoredAt);
    }

    var lock = List<InventoryEntry>.from(locker);
    final storedAt = lockerStoredAt ?? DateTime.now();
    _addWithStackLimit(
      lock,
      item.kind,
      item.key,
      item.quantity,
      unlimitedSlots: true,
      updateList: (v) => lock = v,
    );

    return (locker: lock, lockerStoredAt: storedAt);
  }

  /// 보관함 → 인벤토리로 옮기기. 인벤이 가득 차면 실패합니다.
  static ({
    List<InventoryEntry> inventory,
    bool success,
  }) addToInventory({
    required List<InventoryEntry> inventory,
    required InventoryEntry item,
  }) {
    if (item.quantity <= 0) {
      return (inventory: inventory, success: true);
    }

    var inv = List<InventoryEntry>.from(inventory);
    final remaining = _addWithStackLimit(
      inv,
      item.kind,
      item.key,
      item.quantity,
      unlimitedSlots: false,
      updateList: (v) => inv = v,
    );

    return (inventory: inv, success: remaining <= 0);
  }

  static int _addWithStackLimit(
    List<InventoryEntry> list,
    ItemKind kind,
    String? key,
    int quantity, {
    required bool unlimitedSlots,
    required void Function(List<InventoryEntry>) updateList,
  }) {
    var remaining = quantity;
    final maxStack = kind.maxStackSize;
    final entry = InventoryEntry(kind: kind, key: key, quantity: 1);

    for (var i = 0; i < list.length && remaining > 0; i++) {
      if (!list[i].canStackWith(entry)) continue;

      final space = maxStack - list[i].quantity;
      if (space <= 0) continue;

      final add = remaining < space ? remaining : space;
      list[i] = list[i].copyWith(quantity: list[i].quantity + add);
      remaining -= add;
      updateList(list);
    }

    final slotLimit = unlimitedSlots ? 9999 : GameBalance.inventorySlots;

    while (remaining > 0 && list.length < slotLimit) {
      final add = remaining < maxStack ? remaining : maxStack;
      list.add(InventoryEntry(kind: kind, key: key, quantity: add));
      remaining -= add;
      updateList(list);
    }

    return remaining;
  }

  static List<InventoryEntry> removeQuantity(
    List<InventoryEntry> items,
    ItemKind kind,
    int quantity, {
    String? key,
  }) {
    var remaining = quantity;
    final result = <InventoryEntry>[];

    for (final entry in items) {
      if (remaining <= 0) {
        result.add(entry);
        continue;
      }
      if (entry.kind != kind || (key != null && entry.key != key)) {
        result.add(entry);
        continue;
      }

      if (entry.quantity > remaining) {
        result.add(entry.copyWith(quantity: entry.quantity - remaining));
        remaining = 0;
      } else {
        remaining -= entry.quantity;
      }
    }

    return result;
  }
}
