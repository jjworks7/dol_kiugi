import '../core/constants/game_balance.dart';
import 'gem_type.dart';
import 'inventory_entry.dart';
import 'rock_state.dart';
import 'worker.dart';

/// Firebase에 저장되는 전체 게임 데이터
class GameSave {
  const GameSave({
    this.rock = const RockState(),
    this.workers = const [],
    this.inventory = const [],
    this.locker = const [],
    this.lockerStoredAt,
    this.appliedGemId,
  });

  final RockState rock;
  final List<Worker> workers;
  final List<InventoryEntry> inventory;
  final List<InventoryEntry> locker;
  final DateTime? lockerStoredAt;
  final String? appliedGemId;

  GameSave copyWith({
    RockState? rock,
    List<Worker>? workers,
    List<InventoryEntry>? inventory,
    List<InventoryEntry>? locker,
    DateTime? lockerStoredAt,
    bool clearLockerStoredAt = false,
    String? appliedGemId,
    bool clearAppliedGem = false,
  }) {
    return GameSave(
      rock: rock ?? this.rock,
      workers: workers ?? this.workers,
      inventory: inventory ?? this.inventory,
      locker: locker ?? this.locker,
      lockerStoredAt: clearLockerStoredAt
          ? null
          : (lockerStoredAt ?? this.lockerStoredAt),
      appliedGemId: clearAppliedGem ? null : (appliedGemId ?? this.appliedGemId),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      ...rock.toMap(),
      'workers': workers.map((w) => w.toMap()).toList(),
      'inventory': inventory.map((e) => e.toMap()).toList(),
      'locker': locker.map((e) => e.toMap()).toList(),
      'lockerStoredAt': lockerStoredAt?.toIso8601String(),
      'appliedGemId': appliedGemId,
    };
  }

  /// 새 게임 시작 시 — 모든 원석 10개씩 + 돌멩이 50
  factory GameSave.starter() {
    final inventory = [
      for (final gem in GemType.values)
        InventoryEntry(
          kind: ItemKind.oreShard,
          key: gem.id,
          quantity: GameBalance.itemStackUnit,
        ),
    ];
    return GameSave(
      rock: RockState(lastUpdatedAt: DateTime.now()),
      inventory: inventory,
    );
  }

  factory GameSave.fromMap(Map<String, dynamic> map) {
    return GameSave(
      rock: RockState.fromMap(map),
      workers: _parseList(map['workers'], Worker.fromMap),
      inventory: _parseList(map['inventory'], InventoryEntry.fromMap),
      locker: _parseList(map['locker'], InventoryEntry.fromMap),
      lockerStoredAt: _parseDate(map['lockerStoredAt']),
      appliedGemId: map['appliedGemId'] as String?,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static List<T> _parseList<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) fromMap,
  ) {
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }
}
