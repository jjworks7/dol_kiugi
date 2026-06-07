import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/constants/game_balance.dart';
import '../models/game_save.dart';
import '../models/gem_type.dart';
import '../models/inventory_entry.dart';
import '../models/rock_activity.dart';
import '../models/rock_need.dart';
import '../models/rock_profile.dart';
import '../models/rock_shape.dart';
import '../models/rock_state.dart';
import '../models/shop_item.dart';
import '../models/worker.dart';
import '../services/firebase_service.dart';
import '../services/inventory_logic.dart';
import '../services/rock_name_validator.dart';

/// 돌·재화·탐사·인벤토리·상점 통합 Provider
class RockProvider extends ChangeNotifier {
  RockProvider({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService.instance;

  final FirebaseService _firebaseService;
  final _random = Random();

  GameSave _save = const GameSave();
  bool _isLoading = true;
  bool _loopStarted = false;
  Timer? _moodTimer;
  Timer? _expeditionTimer;
  Timer? _feedbackTimer;
  String? _bubbleFeedback;
  String? _lastActivityMessage;
  String? _lastShopMessage;
  String? _lastBagMessage;
  String? _lastExplorationMessage;
  String? _lastSynthesisMessage;
  String? _lastLockerMessage;
  String? _lastNutrientMessage;

  GameSave get save => _save;
  RockState get state => _save.rock;
  bool get isLoading => _isLoading;
  String? get lastActivityMessage => _lastActivityMessage;
  String? get lastShopMessage => _lastShopMessage;
  String? get lastBagMessage => _lastBagMessage;
  String? get lastExplorationMessage => _lastExplorationMessage;
  String? get lastSynthesisMessage => _lastSynthesisMessage;
  String? get lastLockerMessage => _lastLockerMessage;
  String? get lastNutrientMessage => _lastNutrientMessage;
  int get activeRockIndex => _save.activeRockIndex;

  int get nutrientCount => InventoryLogic.totalQuantity(
        _save.inventory,
        ItemKind.consumable,
        key: 'nutrient',
      );

  List<InventoryEntry> inventoryFor(BagTab tab) =>
      _save.inventory.where((e) => e.kind.bagTab == tab).toList();

  double get moodPercent => _save.rock.moodPercent;
  int get activityPoints => _save.rock.activityPoints;
  int get maxActivityPoints => _save.rock.maxActivityPoints;
  int get pebbles => _save.pebbles;
  int get diamonds => _save.diamonds;
  bool get isAlive => _save.hasRocks && _save.rock.isAlive;
  String get rockName => _save.rock.rockName;
  RockNeed? get currentNeed => _save.rock.currentNeed;
  List<RockProfile> get rocks => _save.rocks;
  bool get needsCharacterSelect => !_save.hasRocks;
  RockShape? get rockShape => _save.activeProfile?.shape;
  List<Worker> get workers => _save.workers;
  List<InventoryEntry> get inventory => _save.inventory;
  List<InventoryEntry> get locker => _save.locker;
  GemType? get appliedGem => GemType.fromId(_save.appliedGemId);
  int get maxInventorySlots => _save.maxInventorySlots;
  int get maxLockerSlots => _save.maxLockerSlots;
  int get inventoryGridRows =>
      GameBalance.inventoryGridRows(_save.inventoryExpansionCount);
  int get lockerGridRows =>
      GameBalance.lockerGridRows(_save.lockerExpansionCount);

  int oreShardCountFor(GemType gem) => InventoryLogic.totalQuantity(
        _save.inventory,
        ItemKind.oreShard,
        key: gem.id,
      );

  String? get bubbleText {
    // 활동 직후 피드백은 최상 컨디션(80%+)에서도 잠시 표시
    if (_bubbleFeedback != null) return _bubbleFeedback;
    if (!_save.rock.isAlive) return 'zzz... 휴면 중';
    if (_isPeakMood) return null;
    return _save.rock.currentNeed?.speechText;
  }

  bool get showSpeechBubble => bubbleText != null;

  bool get _isPeakMood =>
      _save.rock.moodPercent >= GameBalance.peakMoodThreshold;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final loaded = await _firebaseService.loadGameSave();
    _save = _purgeExpiredLocker(loaded.save);
    if (_save.hasRocks) {
      _save = _syncNeedForMood(_applyOfflineMoodDecay(_save));
    }

    _isLoading = false;
    notifyListeners();

    // 클라우드에 빈 데이터로 기존 진행을 덮어쓰지 않도록 보호
    if (loaded.shouldSyncToCloud && (_save.hasRocks || !loaded.hadCloudDoc)) {
      await _persist();
    } else if (loaded.hadCloudDoc && !_save.hasRocks) {
      debugPrint(
        '[RockProvider] 경고: 클라우드에 문서가 있지만 돌 데이터를 읽지 못했습니다. '
        '덮어쓰기를 건너뜁니다.',
      );
    }
  }

  /// 첫 돌 생성 (캐릭터 선택 → 돌 만들기)
  Future<String?> createRock({
    required RockShape shape,
    required String name,
  }) async {
    if (_save.rocks.length >= GameBalance.maxRockSlots) {
      return '돌은 최대 ${GameBalance.maxRockSlots}개까지 키울 수 있어요.';
    }

    final validationError = RockNameValidator.validate(name);
    if (validationError != null) return validationError;

    final trimmed = name.trim();
    final available = await _firebaseService.isRockNameAvailable(trimmed);
    if (!available) {
      return '이미 사용 중인 돌 이름이에요. 다른 이름을 입력해주세요.';
    }

    await _firebaseService.registerRockName(trimmed);

    final profile = RockProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      rockName: trimmed,
      shape: shape,
    );

    _save = _save.copyWith(
      rocks: [..._save.rocks, profile],
      activeRockIndex: _save.rocks.isEmpty ? 0 : _save.activeRockIndex,
    );
    _save = _syncNeedForMood(_save);

    notifyListeners();
    await _persist();
    return null;
  }

  /// 홈 화면에서 키우는 돌 전환
  Future<void> switchActiveRock(int index) async {
    if (index < 0 || index >= _save.rocks.length) return;
    if (index == _save.activeRockIndex) return;

    _save = _save.copyWith(activeRockIndex: index);
    _save = _syncNeedForMood(_save);
    _clearBubbleFeedback();
    notifyListeners();
    await _persist();
  }

  void startGameLoopIfNeeded() {
    if (_loopStarted) return;
    _loopStarted = true;

    _moodTimer = Timer.periodic(GameBalance.moodTickInterval, (_) {
      _tickMood(
        GameBalance.moodDecayPerMinute *
            GameBalance.moodTickInterval.inSeconds /
            60,
      );
    });

    _expeditionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_save.workers.any((w) => w.isExploring || w.hasFinishedExpedition)) {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _moodTimer?.cancel();
    _expeditionTimer?.cancel();
    _feedbackTimer?.cancel();
    super.dispose();
  }

  GameSave _purgeExpiredLocker(GameSave save) {
    final storedAt = save.lockerStoredAt;
    if (storedAt == null || save.locker.isEmpty) return save;

    if (DateTime.now().difference(storedAt) > GameBalance.lockerDuration) {
      return save.copyWith(locker: const [], clearLockerStoredAt: true);
    }
    return save;
  }

  GameSave _applyOfflineMoodDecay(GameSave save) {
    if (!save.hasRocks) return save;

    final rock = save.rock;
    if (!rock.isAlive) return save;

    final last = rock.lastUpdatedAt ?? DateTime.now();
    final elapsedMinutes = DateTime.now().difference(last).inMinutes;
    if (elapsedMinutes <= 0) {
      return save.withActiveRockState(
        (r) => r.copyWith(lastUpdatedAt: DateTime.now()),
      );
    }

    final decay = elapsedMinutes * GameBalance.moodDecayPerMinute;
    return save.withActiveRockState(
      (r) => _applyMoodChange(
        r.copyWith(lastUpdatedAt: DateTime.now()),
        r.moodPercent - decay,
      ),
    );
  }

  void _tickMood(double amount) {
    if (!_save.hasRocks || !_save.rock.isAlive) return;

    _save = _syncNeedForMood(
      _save.withActiveRockState(
        (r) => _applyMoodChange(
          r,
          r.moodPercent - amount,
          updateTimestamp: true,
        ),
      ),
    );

    notifyListeners();
    _persist();
  }

  RockState _applyMoodChange(
    RockState base,
    double newMood, {
    bool updateTimestamp = false,
  }) {
    final clamped = newMood.clamp(0.0, 100.0);
    if (clamped <= 0) {
      return base.copyWith(
        moodPercent: 0,
        isAlive: false,
        clearNeed: true,
        lastUpdatedAt: updateTimestamp ? DateTime.now() : base.lastUpdatedAt,
      );
    }
    return base.copyWith(
      moodPercent: clamped,
      lastUpdatedAt: updateTimestamp ? DateTime.now() : base.lastUpdatedAt,
    );
  }

  GameSave _syncNeedForMood(GameSave save) {
    if (!save.hasRocks) return save;

    final rock = save.rock;
    if (!rock.isAlive || rock.moodPercent >= GameBalance.peakMoodThreshold) {
      return save.withActiveRockState((r) => r.copyWith(clearNeed: true));
    }
    if (rock.currentNeed == null && _bubbleFeedback == null) {
      return save.withActiveRockState(
        (r) => r.copyWith(currentNeed: _randomNeed()),
      );
    }
    return save;
  }

  RockNeed _randomNeed() => RockNeed.values[_random.nextInt(RockNeed.values.length)];

  void _clearBubbleFeedback() {
    _feedbackTimer?.cancel();
    _bubbleFeedback = null;
  }

  void _scheduleAfterFeedback() {
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(GameBalance.speechBubbleFeedbackDuration, () {
      _bubbleFeedback = null;
      _save = _save.withActiveRockState((r) {
        if (r.isAlive && !_isPeakMood) {
          return r.copyWith(currentNeed: _randomNeed());
        }
        return r.copyWith(clearNeed: true);
      });
      notifyListeners();
      _persist();
    });
  }

  Future<String?> performActivity(RockActivity activity) async {
    _lastActivityMessage = null;

    if (!_save.rock.isAlive) {
      _lastActivityMessage = '돌이 휴면 상태예요. 상점에서 부활의 돌을 구매하세요.';
      notifyListeners();
      return _lastActivityMessage;
    }

    if (_save.rock.activityPoints <= 0) {
      _lastActivityMessage = '활동 수치가 없어요. 상점에서 영양제를 구매하세요.';
      notifyListeners();
      return _lastActivityMessage;
    }

    final need = _save.rock.currentNeed;
    final isMatch = need != null && need.correctActivity == activity;
    final moodBoost = isMatch
        ? GameBalance.moodBoostOnMatch
        : GameBalance.moodBoostOnMismatch;

    _save = _save.withActiveRockState((r) {
      var next = r.copyWith(
        activityPoints: r.activityPoints - GameBalance.activityPointCost,
        clearNeed: true,
        lastUpdatedAt: DateTime.now(),
      );
      return _applyMoodChange(next, next.moodPercent + moodBoost);
    });
    _bubbleFeedback = isMatch
        ? activity.successMessage
        : '원하던 게 이게 아닌데...';

    _scheduleAfterFeedback();
    notifyListeners();
    await _persist();
    return null;
  }

  Future<String?> purchaseShopItem(ShopItem item) async {
    _lastShopMessage = null;
    final rock = _save.rock;

    switch (item) {
      case ShopItem.nutrient:
        if (_save.pebbles < item.price) {
          _lastShopMessage = '돌멩이가 부족해요. (필요: ${item.price})';
          notifyListeners();
          return _lastShopMessage;
        }
        final nutrientResult = InventoryLogic.addToInventory(
          inventory: _save.inventory,
          item: const InventoryEntry(
            kind: ItemKind.consumable,
            key: 'nutrient',
            quantity: 1,
          ),
          maxSlots: _save.maxInventorySlots,
        );
        if (!nutrientResult.success) {
          _lastShopMessage = '가방이 가득 찼어요. 칸을 비운 뒤 다시 구매하세요.';
          notifyListeners();
          return _lastShopMessage;
        }
        _save = _save.copyWith(
          pebbles: _save.pebbles - item.price,
          inventory: nutrientResult.inventory,
        );
        _lastShopMessage = '영양제를 가방 소비 칸에 넣었어요!';

      case ShopItem.reviveStone:
        if (_save.diamonds < item.price) {
          _lastShopMessage = '다이아가 부족해요. (필요: ${item.price})';
          notifyListeners();
          return _lastShopMessage;
        }
        if (rock.isAlive) {
          _lastShopMessage = '돌이 이미 건강해요. 부활이 필요 없어요.';
          notifyListeners();
          return _lastShopMessage;
        }
        _save = _save.copyWith(diamonds: _save.diamonds - item.price).withActiveRockState(
          (r) => _applyMoodChange(
            r.copyWith(
              isAlive: true,
              activityPoints: r.maxActivityPoints,
              currentNeed: _randomNeed(),
              lastUpdatedAt: DateTime.now(),
            ),
            GameBalance.reviveMoodPercent,
          ),
        );
        _lastShopMessage =
            '부활의 돌 사용! 돌이 깨어났어요. (기분 ${GameBalance.reviveMoodPercent.toInt()}%)';
    }
    notifyListeners();
    await _persist();
    return _lastShopMessage;
  }

  /// 가방의 영양제 사용 — 활동 수치 회복
  Future<String?> useNutrient() async {
    _lastNutrientMessage = null;

    if (!_save.hasRocks) {
      _lastNutrientMessage = '키우는 돌이 없어요.';
      notifyListeners();
      return _lastNutrientMessage;
    }
    if (nutrientCount < 1) {
      _lastNutrientMessage = '영양제가 없어요. 상점에서 구매하세요.';
      notifyListeners();
      return _lastNutrientMessage;
    }
    if (!_save.rock.isAlive) {
      _lastNutrientMessage = '휴면 상태에서는 사용할 수 없어요.';
      notifyListeners();
      return _lastNutrientMessage;
    }
    if (_save.rock.activityPoints >= _save.rock.maxActivityPoints) {
      _lastNutrientMessage = '활동 수치가 이미 가득 차 있어요.';
      notifyListeners();
      return _lastNutrientMessage;
    }

    final inventory = InventoryLogic.removeQuantity(
      _save.inventory,
      ItemKind.consumable,
      1,
      key: 'nutrient',
    );

    _save = _save
        .copyWith(inventory: inventory)
        .withActiveRockState(
          (r) => r.copyWith(
            activityPoints: r.maxActivityPoints,
            lastUpdatedAt: DateTime.now(),
          ),
        );

    _lastNutrientMessage = '영양제 사용! 활동 수치가 가득 찼어요.';
    notifyListeners();
    await _persist();
    return _lastNutrientMessage;
  }

  /// 일꾼 고용
  Future<String?> hireWorker() async {
    _lastExplorationMessage = null;

    if (_save.workers.length >= GameBalance.maxWorkers) {
      _lastExplorationMessage = '일꾼은 최대 ${GameBalance.maxWorkers}명까지 고용할 수 있어요.';
      notifyListeners();
      return _lastExplorationMessage;
    }

    if (_save.pebbles < GameBalance.hireWorkerPebblesCost) {
      _lastExplorationMessage =
          '돌멩이가 부족해요. (필요: ${GameBalance.hireWorkerPebblesCost})';
      notifyListeners();
      return _lastExplorationMessage;
    }

    final nextId = _save.workers.isEmpty
        ? 1
        : _save.workers.map((w) => w.id).reduce(max) + 1;

    _save = _save.copyWith(
      pebbles: _save.pebbles - GameBalance.hireWorkerPebblesCost,
      workers: [..._save.workers, Worker(id: nextId)],
    );

    _lastExplorationMessage = '일꾼을 고용했어요! (Lv.1)';
    notifyListeners();
    await _persist();
    return _lastExplorationMessage;
  }

  /// 탐사 보내기
  Future<String?> startExpedition(int workerId) async {
    _lastExplorationMessage = null;

    final index = _save.workers.indexWhere((w) => w.id == workerId);
    if (index < 0) return null;

    final worker = _save.workers[index];
    if (worker.isExploring) {
      _lastExplorationMessage = '이미 탐사 중이에요.';
      notifyListeners();
      return _lastExplorationMessage;
    }
    if (worker.hasFinishedExpedition) {
      _lastExplorationMessage = '보상을 먼저 받아주세요.';
      notifyListeners();
      return _lastExplorationMessage;
    }

    final updated = worker.copyWith(
      expeditionEndAt: DateTime.now().add(GameBalance.expeditionDuration),
    );
    final workers = List<Worker>.from(_save.workers)..[index] = updated;
    _save = _save.copyWith(workers: workers);

    _lastExplorationMessage = '탐사를 시작했어요! (${GameBalance.expeditionDuration.inMinutes}분)';
    notifyListeners();
    await _persist();
    return _lastExplorationMessage;
  }

  /// 탐사 보상 수령
  Future<String?> collectExpedition(int workerId) async {
    _lastExplorationMessage = null;

    final index = _save.workers.indexWhere((w) => w.id == workerId);
    if (index < 0) return null;

    final worker = _save.workers[index];
    if (!worker.hasFinishedExpedition) {
      _lastExplorationMessage = '아직 탐사가 끝나지 않았어요.';
      notifyListeners();
      return _lastExplorationMessage;
    }

    final reward = _rollExpeditionReward();
    _applyExpeditionReward(reward);

    final workers = List<Worker>.from(_save.workers)
      ..[index] = worker.copyWith(clearExpedition: true);

    _save = _save.copyWith(workers: workers);
    _lastExplorationMessage = reward.message;
    notifyListeners();
    await _persist();
    return _lastExplorationMessage;
  }

  ({List<InventoryEntry> items, int pebbles, String message}) _rollExpeditionReward() {
    final shardCounts = <String, int>{};
    for (var i = 0; i < GameBalance.expeditionOreShardCount; i++) {
      final gem = GemType.rollExpeditionOre(_random);
      shardCounts[gem.id] = (shardCounts[gem.id] ?? 0) + 1;
    }

    final items = shardCounts.entries
        .map(
          (e) => InventoryEntry(
            kind: ItemKind.oreShard,
            key: e.key,
            quantity: e.value,
          ),
        )
        .toList();

    if (_random.nextInt(100) < GameBalance.expeditionMbtiLetterChancePercent) {
      const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
      final letter = letters[_random.nextInt(letters.length)];
      items.add(
        InventoryEntry(kind: ItemKind.mbtiLetter, key: letter, quantity: 1),
      );
    }

    final pebbles = GameBalance.expeditionPebblesMin +
        _random.nextInt(
          GameBalance.expeditionPebblesMax - GameBalance.expeditionPebblesMin + 1,
        );
    final mbtiBonus = items.any((e) => e.kind == ItemKind.mbtiLetter);
    final message = mbtiBonus
        ? '탐사 완료! 일꾼의 가방이 보관함으로 갔어요. (알파벳 포함)'
        : '탐사 완료! 일꾼의 가방이 보관함으로 갔어요.';

    return (
      items: items,
      pebbles: pebbles,
      message: message,
    );
  }

  void _applyExpeditionReward(
    ({List<InventoryEntry> items, int pebbles, String message}) reward,
  ) {
    final bag = InventoryEntry.rewardBag(
      bagKey: RewardBagKey.workerExpedition,
      contents: reward.items,
      bonusPebbles: reward.pebbles,
    );

    final result = InventoryLogic.addToLocker(
      locker: _save.locker,
      lockerStoredAt: _save.lockerStoredAt,
      item: bag,
      maxSlots: _save.maxLockerSlots,
    );

    _save = _save.copyWith(
      locker: result.locker,
      lockerStoredAt: result.lockerStoredAt,
    );
  }

  /// 동일 원석 조각 10개 → 해당 종류의 온전한 보석
  Future<String?> refineOreShards(GemType gemType) async {
    _lastSynthesisMessage = null;

    final shardCount = oreShardCountFor(gemType);
    if (shardCount < GameBalance.oreShardsToRefine) {
      _lastSynthesisMessage =
          '${gemType.label} 원석 조각이 부족해요. (${GameBalance.oreShardsToRefine}개 필요, 보유 $shardCount개)';
      notifyListeners();
      return _lastSynthesisMessage;
    }

    if (_save.pebbles < GameBalance.refinePebblesCost) {
      _lastSynthesisMessage =
          '돌멩이가 부족해요. (재련 비용: ${GameBalance.refinePebblesCost})';
      notifyListeners();
      return _lastSynthesisMessage;
    }

    final inventory = InventoryLogic.removeQuantity(
      _save.inventory,
      ItemKind.oreShard,
      GameBalance.oreShardsToRefine,
      key: gemType.id,
    );

    final lockerResult = InventoryLogic.addToLocker(
      locker: _save.locker,
      lockerStoredAt: _save.lockerStoredAt,
      item: InventoryEntry(kind: ItemKind.gem, key: gemType.id, quantity: 1),
      maxSlots: _save.maxLockerSlots,
    );

    if (!lockerResult.success) {
      _lastSynthesisMessage = '보관함이 가득 찼어요. 칸을 확장하거나 비운 뒤 다시 시도하세요.';
      notifyListeners();
      return _lastSynthesisMessage;
    }

    _save = _save.copyWith(
      pebbles: _save.pebbles - GameBalance.refinePebblesCost,
      inventory: inventory,
      locker: lockerResult.locker,
      lockerStoredAt: lockerResult.lockerStoredAt,
    );

    _lastSynthesisMessage = '${gemType.label} 보석을 만들었어요! 보관함을 확인하세요.';
    notifyListeners();
    await _persist();
    return _lastSynthesisMessage;
  }

  /// 합성 — 보석으로 돌 색상 변경
  Future<String?> synthesizeGem(GemType gem) async {
    _lastSynthesisMessage = null;

    final count = InventoryLogic.totalQuantity(
      _save.inventory,
      ItemKind.gem,
      key: gem.id,
    );
    if (count < 1) {
      _lastSynthesisMessage = '${gem.label} 보석이 없어요.';
      notifyListeners();
      return _lastSynthesisMessage;
    }

    final inventory = InventoryLogic.removeQuantity(
      _save.inventory,
      ItemKind.gem,
      1,
      key: gem.id,
    );

    _save = _save
        .updateActiveProfile((p) => p.copyWith(appliedGemId: gem.id))
        .copyWith(inventory: inventory);

    _lastSynthesisMessage = '돌이 ${gem.label} 색으로 변했어요!';
    notifyListeners();
    await _persist();
    return _lastSynthesisMessage;
  }

  /// 보관함 항목 수령 가능 여부 (인벤토리 칸)
  bool canClaimLockerEntry(InventoryEntry entry) {
    final items = InventoryLogic.inventoryItemsFromLockerEntry(entry);
    return InventoryLogic.canFitAllInInventory(
      inventory: _save.inventory,
      items: items,
      maxSlots: _save.maxInventorySlots,
    );
  }

  /// 보관함 → 인벤토리 (일반 아이템 1칸)
  Future<String?> claimFromLocker(InventoryEntry entry) async {
    _lastLockerMessage = null;

    if (entry.isRewardBag) {
      _lastLockerMessage = '가방은 탭해서 내용을 확인한 뒤 수령하세요.';
      notifyListeners();
      return _lastLockerMessage;
    }

    return _claimLockerEntryAt(entry);
  }

  /// 보상 가방 수령 — 내용물 + 돌멩이를 인벤·재화로 이동
  Future<String?> claimRewardBag(InventoryEntry entry) async {
    _lastLockerMessage = null;

    if (!entry.isRewardBag) {
      _lastLockerMessage = '보상 가방이 아니에요.';
      notifyListeners();
      return _lastLockerMessage;
    }

    return _claimLockerEntryAt(entry);
  }

  /// 보관함 전체 수령
  Future<String?> claimAllFromLocker() async {
    _lastLockerMessage = null;

    if (_save.locker.isEmpty) {
      _lastLockerMessage = '보관함이 비어 있어요.';
      notifyListeners();
      return _lastLockerMessage;
    }

    var inventory = _save.inventory;
    var pebbles = _save.pebbles;
    final remaining = <InventoryEntry>[];
    var claimedCount = 0;

    for (var i = 0; i < _save.locker.length; i++) {
      final entry = _save.locker[i];
      final items = InventoryLogic.inventoryItemsFromLockerEntry(entry);
      if (!InventoryLogic.canFitAllInInventory(
        inventory: inventory,
        items: items,
        maxSlots: _save.maxInventorySlots,
      )) {
        remaining.addAll(_save.locker.sublist(i));
        break;
      }

      for (final item in items) {
        final result = InventoryLogic.addToInventory(
          inventory: inventory,
          item: item,
          maxSlots: _save.maxInventorySlots,
        );
        inventory = result.inventory;
      }
      pebbles += entry.bonusPebbles ?? 0;
      claimedCount++;
    }

    if (claimedCount == 0 && remaining.isNotEmpty) {
      _lastLockerMessage = '인벤토리가 가득 찼어요. 칸을 비운 뒤 다시 시도하세요.';
    } else if (remaining.isNotEmpty) {
      _lastLockerMessage =
          '$claimedCount개 수령했어요. 인벤토리가 가득 차서 나머지는 보관함에 남았어요.';
    } else {
      _lastLockerMessage = '보관함 아이템 $claimedCount개를 모두 인벤토리로 옮겼어요.';
    }

    _save = _save.copyWith(
      inventory: inventory,
      pebbles: pebbles,
      locker: remaining,
      clearLockerStoredAt: remaining.isEmpty,
    );
    notifyListeners();
    await _persist();
    return _lastLockerMessage;
  }

  Future<String?> _claimLockerEntryAt(InventoryEntry entry) async {
    final idx = _save.locker.indexWhere((e) => identical(e, entry));
    final matchIdx = idx >= 0
        ? idx
        : _save.locker.indexWhere(
            (e) => e.isRewardBag && entry.isRewardBag && e.key == entry.key,
          );

    if (matchIdx < 0) {
      _lastLockerMessage = '보관함에 해당 아이템이 없어요.';
      notifyListeners();
      return _lastLockerMessage;
    }

    final locker = List<InventoryEntry>.from(_save.locker);
    final item = locker.removeAt(matchIdx);
    final items = InventoryLogic.inventoryItemsFromLockerEntry(item);

    if (!InventoryLogic.canFitAllInInventory(
      inventory: _save.inventory,
      items: items,
      maxSlots: _save.maxInventorySlots,
    )) {
      locker.insert(matchIdx, item);
      _lastLockerMessage = '인벤토리가 가득 찼어요. 칸을 비운 뒤 다시 시도하세요.';
      _save = _save.copyWith(locker: locker);
      notifyListeners();
      await _persist();
      return _lastLockerMessage;
    }

    var inventory = _save.inventory;
    for (final part in items) {
      final result = InventoryLogic.addToInventory(
        inventory: inventory,
        item: part,
        maxSlots: _save.maxInventorySlots,
      );
      inventory = result.inventory;
    }

    final pebbles = _save.pebbles + (item.bonusPebbles ?? 0);
    final label = item.isRewardBag ? item.displayName : items.first.displayName;

    _lastLockerMessage = item.isRewardBag
        ? '$label 내용을 모두 인벤토리로 옮겼어요.'
        : '$label 을(를) 인벤토리에 넣었어요.';

    _save = _save.copyWith(
      inventory: inventory,
      pebbles: pebbles,
      locker: locker,
      clearLockerStoredAt: locker.isEmpty,
    );

    notifyListeners();
    await _persist();
    return _lastLockerMessage;
  }

  /// 가방 인벤토리 5칸 확장 (다이아)
  Future<String?> buyInventoryExpansion() async {
    _lastBagMessage = null;
    final cost = GameBalance.inventoryExpansionDiamondCost;

    if (_save.diamonds < cost) {
      _lastBagMessage = '다이아가 부족해요. (필요: $cost)';
      notifyListeners();
      return _lastBagMessage;
    }

    _save = _save.copyWith(
      diamonds: _save.diamonds - cost,
      inventoryExpansionCount: _save.inventoryExpansionCount + 1,
    );
    _lastBagMessage =
        '인벤토리가 5칸 늘어났어요! (총 ${_save.maxInventorySlots}칸)';
    notifyListeners();
    await _persist();
    return _lastBagMessage;
  }

  /// 보관함 5칸 확장 (다이아)
  Future<String?> buyLockerExpansion() async {
    _lastLockerMessage = null;
    final cost = GameBalance.lockerExpansionDiamondCost;

    if (_save.diamonds < cost) {
      _lastLockerMessage = '다이아가 부족해요. (필요: $cost)';
      notifyListeners();
      return _lastLockerMessage;
    }

    _save = _save.copyWith(
      diamonds: _save.diamonds - cost,
      lockerExpansionCount: _save.lockerExpansionCount + 1,
    );
    _lastLockerMessage = '보관함이 5칸 늘어났어요! (총 ${_save.maxLockerSlots}칸)';
    notifyListeners();
    await _persist();
    return _lastLockerMessage;
  }

  Future<void> _persist() async {
    await _firebaseService.saveGameSave(_save);
  }
}
