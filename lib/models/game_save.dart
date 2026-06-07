import '../core/constants/game_balance.dart';
import 'gem_type.dart';
import 'inventory_entry.dart';
import 'rock_profile.dart';
import 'rock_shape.dart';
import 'rock_state.dart';
import 'worker.dart';

/// Firebase에 저장되는 전체 게임 데이터
class GameSave {
  const GameSave({
    this.pebbles = GameBalance.startingPebbles,
    this.diamonds = GameBalance.startingDiamonds,
    this.rocks = const [],
    this.activeRockIndex = 0,
    this.workers = const [],
    this.inventory = const [],
    this.locker = const [],
    this.lockerStoredAt,
    this.inventoryExpansionCount = 0,
    this.lockerExpansionCount = 0,
  });

  final int pebbles;
  final int diamonds;
  final List<RockProfile> rocks;
  final int activeRockIndex;
  final List<Worker> workers;
  final List<InventoryEntry> inventory;
  final List<InventoryEntry> locker;
  final DateTime? lockerStoredAt;
  final int inventoryExpansionCount;
  final int lockerExpansionCount;

  bool get hasRocks => rocks.isNotEmpty;

  RockProfile? get activeProfile =>
      rocks.isEmpty ? null : rocks[activeRockIndex.clamp(0, rocks.length - 1)];

  String? get appliedGemId => activeProfile?.appliedGemId;

  int get maxInventorySlots =>
      GameBalance.inventoryMaxSlots(inventoryExpansionCount);

  int get maxLockerSlots => GameBalance.lockerMaxSlots(lockerExpansionCount);

  /// UI·Flame 호환용 — 현재 선택 돌 상태
  RockState get rock {
    final profile = activeProfile;
    if (profile == null) {
      return RockState(pebbles: pebbles, diamonds: diamonds);
    }
    return profile.toRockState(pebbles: pebbles, diamonds: diamonds);
  }

  GameSave copyWith({
    int? pebbles,
    int? diamonds,
    List<RockProfile>? rocks,
    int? activeRockIndex,
    List<Worker>? workers,
    List<InventoryEntry>? inventory,
    List<InventoryEntry>? locker,
    DateTime? lockerStoredAt,
    bool clearLockerStoredAt = false,
    int? inventoryExpansionCount,
    int? lockerExpansionCount,
  }) {
    return GameSave(
      pebbles: pebbles ?? this.pebbles,
      diamonds: diamonds ?? this.diamonds,
      rocks: rocks ?? this.rocks,
      activeRockIndex: activeRockIndex ?? this.activeRockIndex,
      workers: workers ?? this.workers,
      inventory: inventory ?? this.inventory,
      locker: locker ?? this.locker,
      lockerStoredAt: clearLockerStoredAt
          ? null
          : (lockerStoredAt ?? this.lockerStoredAt),
      inventoryExpansionCount:
          inventoryExpansionCount ?? this.inventoryExpansionCount,
      lockerExpansionCount: lockerExpansionCount ?? this.lockerExpansionCount,
    );
  }

  GameSave updateActiveProfile(RockProfile Function(RockProfile) update) {
    if (rocks.isEmpty) return this;
    final idx = activeRockIndex.clamp(0, rocks.length - 1);
    final updated = List<RockProfile>.from(rocks);
    updated[idx] = update(updated[idx]);
    return copyWith(rocks: updated);
  }

  /// Provider에서 RockState 기반으로 현재 돌만 수정
  GameSave withActiveRockState(RockState Function(RockState) mutate) {
    if (!hasRocks) return this;
    final next = mutate(rock);
    return updateActiveProfile(
      (p) => p.copyWith(
        moodPercent: next.moodPercent,
        activityPoints: next.activityPoints,
        maxActivityPoints: next.maxActivityPoints,
        isAlive: next.isAlive,
        rockName: next.rockName,
        currentNeed: next.currentNeed,
        clearNeed: next.currentNeed == null,
        lastUpdatedAt: next.lastUpdatedAt,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'saveVersion': 2,
      'pebbles': pebbles,
      'diamonds': diamonds,
      'rocks': rocks.map((r) => r.toMap()).toList(),
      'activeRockIndex': activeRockIndex,
      'workers': workers.map((w) => w.toMap()).toList(),
      'inventory': inventory.map((e) => e.toMap()).toList(),
      'locker': locker.map((e) => e.toMap()).toList(),
      'lockerStoredAt': lockerStoredAt?.toIso8601String(),
      'inventoryExpansionCount': inventoryExpansionCount,
      'lockerExpansionCount': lockerExpansionCount,
    };
  }

  /// 신규 계정 — 돌 없음, 재화 100/100, 테스트 재료
  factory GameSave.newAccount() {
    final inventory = <InventoryEntry>[
      for (final gem in GemType.values)
        InventoryEntry(
          kind: ItemKind.oreShard,
          key: gem.id,
          quantity: GameBalance.itemStackUnit,
        ),
      for (final gem in GemType.values)
        InventoryEntry(
          kind: ItemKind.gem,
          key: gem.id,
          quantity: 1,
        ),
    ];
    return GameSave(inventory: inventory);
  }

  factory GameSave.fromMap(Map<String, dynamic> map) {
    if (map['rocks'] is List) {
      final rocks = _parseList(map['rocks'], RockProfile.fromMap);
      if (rocks.isNotEmpty) {
        return _fromAccountFields(map, rocks: rocks);
      }
      if (_looksLikeLegacyRockDoc(map)) {
        return _fromLegacyMap(map);
      }
      return _fromAccountFields(map, rocks: const []);
    }

    if (_looksLikeLegacyRockDoc(map)) {
      return _fromLegacyMap(map);
    }

    return _fromAccountFields(map, rocks: const []);
  }

  static bool _looksLikeLegacyRockDoc(Map<String, dynamic> map) =>
      map.containsKey('moodPercent') ||
      map.containsKey('rockName') ||
      map.containsKey('activityPoints');

  static GameSave _fromAccountFields(
    Map<String, dynamic> map, {
    required List<RockProfile> rocks,
  }) {
    return GameSave(
      pebbles: (map['pebbles'] as num?)?.toInt() ?? GameBalance.startingPebbles,
      diamonds:
          (map['diamonds'] as num?)?.toInt() ?? GameBalance.startingDiamonds,
      rocks: rocks,
      activeRockIndex: (map['activeRockIndex'] as num?)?.toInt() ?? 0,
      workers: _parseList(map['workers'], Worker.fromMap),
      inventory: _parseList(map['inventory'], InventoryEntry.fromMap),
      locker: _parseList(map['locker'], InventoryEntry.fromMap),
      lockerStoredAt: _parseDate(map['lockerStoredAt']),
      inventoryExpansionCount:
          (map['inventoryExpansionCount'] as num?)?.toInt() ?? 0,
      lockerExpansionCount:
          (map['lockerExpansionCount'] as num?)?.toInt() ?? 0,
    );
  }

  static GameSave _fromLegacyMap(Map<String, dynamic> map) {
    final legacyRock = RockState.fromMap(map);
    final legacyGem = map['appliedGemId'] as String?;
    final profile = RockProfile(
      id: 'legacy',
      rockName: legacyRock.rockName,
      shape: RockShape.squished1,
      moodPercent: legacyRock.moodPercent,
      activityPoints: legacyRock.activityPoints,
      maxActivityPoints: legacyRock.maxActivityPoints,
      isAlive: legacyRock.isAlive,
      currentNeed: legacyRock.currentNeed,
      lastUpdatedAt: legacyRock.lastUpdatedAt,
      appliedGemId: legacyGem,
    );

    return GameSave(
      pebbles: (map['pebbles'] as num?)?.toInt() ?? legacyRock.pebbles,
      diamonds: (map['diamonds'] as num?)?.toInt() ?? legacyRock.diamonds,
      rocks: [profile],
      workers: _parseList(map['workers'], Worker.fromMap),
      inventory: _parseList(map['inventory'], InventoryEntry.fromMap),
      locker: _parseList(map['locker'], InventoryEntry.fromMap),
      lockerStoredAt: _parseDate(map['lockerStoredAt']),
      inventoryExpansionCount:
          (map['inventoryExpansionCount'] as num?)?.toInt() ?? 0,
      lockerExpansionCount:
          (map['lockerExpansionCount'] as num?)?.toInt() ?? 0,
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
