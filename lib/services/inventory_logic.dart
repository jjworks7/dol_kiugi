import '../models/inventory_entry.dart';



/// 인벤토리·보관함 아이템 추가/제거 계산

class InventoryLogic {

  const InventoryLogic._();



  static int totalQuantity(List<InventoryEntry> items, ItemKind kind, {String? key}) {

    return items

        .where((e) => e.kind == kind && (key == null || e.key == key))

        .fold(0, (sum, e) => sum + e.quantity);

  }



  /// 획득 아이템은 보관함으로 — 칸이 부족하면 실패

  static ({

    List<InventoryEntry> locker,

    DateTime? lockerStoredAt,

    bool success,

  }) addToLocker({

    required List<InventoryEntry> locker,

    required DateTime? lockerStoredAt,

    required InventoryEntry item,

    required int maxSlots,

  }) {

    if (item.quantity <= 0) {

      return (locker: locker, lockerStoredAt: lockerStoredAt, success: true);

    }



    var lock = List<InventoryEntry>.from(locker);

    final storedAt = lockerStoredAt ?? DateTime.now();

    final remaining = _addWithStackLimit(

      lock,

      item.kind,

      item.key,

      item.quantity,

      maxSlots: maxSlots,

      updateList: (v) => lock = v,

    );



    return (

      locker: lock,

      lockerStoredAt: storedAt,

      success: remaining <= 0,

    );

  }



  /// 보관함 → 인벤토리. 인벤 칸이 부족하면 실패

  static ({

    List<InventoryEntry> inventory,

    bool success,

  }) addToInventory({

    required List<InventoryEntry> inventory,

    required InventoryEntry item,

    required int maxSlots,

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

      maxSlots: maxSlots,

      updateList: (v) => inv = v,

    );



    return (inventory: inv, success: remaining <= 0);

  }



  static int _addWithStackLimit(

    List<InventoryEntry> list,

    ItemKind kind,

    String? key,

    int quantity, {

    required int maxSlots,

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



    while (remaining > 0 && list.length < maxSlots) {

      final add = remaining < maxStack ? remaining : maxStack;

      list.add(InventoryEntry(kind: kind, key: key, quantity: add));

      remaining -= add;

      updateList(list);

    }



    return remaining;

  }



  /// 인벤토리에 아이템들을 모두 넣을 수 있는지 (시뮬레이션)
  static bool canFitAllInInventory({
    required List<InventoryEntry> inventory,
    required List<InventoryEntry> items,
    required int maxSlots,
  }) {
    var simulated = List<InventoryEntry>.from(inventory);
    for (final item in items) {
      if (item.quantity <= 0) continue;
      final remaining = _addWithStackLimit(
        simulated,
        item.kind,
        item.key,
        item.quantity,
        maxSlots: maxSlots,
        updateList: (v) => simulated = v,
      );
      if (remaining > 0) return false;
    }
    return true;
  }

  /// 보관함 항목 수령 시 인벤토리에 필요한 아이템 목록
  static List<InventoryEntry> inventoryItemsFromLockerEntry(
    InventoryEntry entry,
  ) {
    if (entry.isRewardBag) {
      return List<InventoryEntry>.from(entry.contents ?? const []);
    }
    return [entry];
  }

  /// 전체받기 미리보기용 — 보관함 전체를 펼친 목록
  static List<LockerItemLine> flattenLockerForPreview(
    List<InventoryEntry> locker,
  ) {
    final lines = <LockerItemLine>[];
    for (final entry in locker) {
      lines.addAll(entry.detailLines);
    }
    return lines;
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

