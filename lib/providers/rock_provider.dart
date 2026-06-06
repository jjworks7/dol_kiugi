import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/constants/game_balance.dart';
import '../models/game_save.dart';
import '../models/gem_type.dart';
import '../models/inventory_entry.dart';
import '../models/rock_activity.dart';
import '../models/rock_need.dart';
import '../models/rock_state.dart';
import '../models/shop_item.dart';
import '../models/worker.dart';
import '../services/firebase_service.dart';
import '../services/inventory_logic.dart';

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

  GameSave get save => _save;
  RockState get state => _save.rock;
  bool get isLoading => _isLoading;
  String? get lastActivityMessage => _lastActivityMessage;
  String? get lastShopMessage => _lastShopMessage;
  String? get lastBagMessage => _lastBagMessage;
  String? get lastExplorationMessage => _lastExplorationMessage;
  String? get lastSynthesisMessage => _lastSynthesisMessage;
  String? get lastLockerMessage => _lastLockerMessage;

  List<InventoryEntry> inventoryFor(BagTab tab) =>
      _save.inventory.where((e) => e.kind.bagTab == tab).toList();

  double get moodPercent => _save.rock.moodPercent;
  int get activityPoints => _save.rock.activityPoints;
  int get maxActivityPoints => _save.rock.maxActivityPoints;
  int get pebbles => _save.rock.pebbles;
  int get diamonds => _save.rock.diamonds;
  bool get isAlive => _save.rock.isAlive;
  String get rockName => _save.rock.rockName;
  RockNeed? get currentNeed => _save.rock.currentNeed;
  List<Worker> get workers => _save.workers;
  List<InventoryEntry> get inventory => _save.inventory;
  List<InventoryEntry> get locker => _save.locker;
  GemType? get appliedGem => GemType.fromId(_save.appliedGemId);

  int oreShardCountFor(GemType gem) => InventoryLogic.totalQuantity(
        _save.inventory,
        ItemKind.oreShard,
        key: gem.id,
      );

  String? get bubbleText {
    if (!_save.rock.isAlive) return 'zzz... 휴면 중';
    if (_isPeakMood) return null;
    if (_bubbleFeedback != null) return _bubbleFeedback;
    return _save.rock.currentNeed?.speechText;
  }

  bool get showSpeechBubble => bubbleText != null;

  bool get _isPeakMood =>
      _save.rock.moodPercent >= GameBalance.peakMoodThreshold;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final saved = await _firebaseService.loadGameSave();
    if (saved != null) {
      _save = _purgeExpiredLocker(_syncNeedForMood(_applyOfflineMoodDecay(saved)));
    } else {
      _save = _syncNeedForMood(GameSave.starter());
    }

    _isLoading = false;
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

    _expeditionTimer = Timer.periodic(const Duration(seconds: 5), (_) {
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
    final rock = save.rock;
    if (!rock.isAlive) return save;

    final last = rock.lastUpdatedAt ?? DateTime.now();
    final elapsedMinutes = DateTime.now().difference(last).inMinutes;
    if (elapsedMinutes <= 0) {
      return save.copyWith(rock: rock.copyWith(lastUpdatedAt: DateTime.now()));
    }

    final decay = elapsedMinutes * GameBalance.moodDecayPerMinute;
    return save.copyWith(
      rock: _applyMoodChange(
        rock.copyWith(lastUpdatedAt: DateTime.now()),
        rock.moodPercent - decay,
      ),
    );
  }

  void _tickMood(double amount) {
    if (!_save.rock.isAlive) return;

    final wasPeak = _isPeakMood;
    _save = _syncNeedForMood(
      _save.copyWith(
        rock: _applyMoodChange(
          _save.rock,
          _save.rock.moodPercent - amount,
          updateTimestamp: true,
        ),
      ),
    );

    if (!wasPeak && _isPeakMood) _clearBubbleFeedback();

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
    final rock = save.rock;
    if (!rock.isAlive || rock.moodPercent >= GameBalance.peakMoodThreshold) {
      return save.copyWith(rock: rock.copyWith(clearNeed: true));
    }
    if (rock.currentNeed == null && _bubbleFeedback == null) {
      return save.copyWith(rock: rock.copyWith(currentNeed: _randomNeed()));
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
      var rock = _save.rock;

      if (rock.isAlive && !_isPeakMood) {
        rock = rock.copyWith(currentNeed: _randomNeed());
      } else {
        rock = rock.copyWith(clearNeed: true);
      }

      _save = _save.copyWith(rock: rock);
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

    var rock = _save.rock.copyWith(
      activityPoints: _save.rock.activityPoints - GameBalance.activityPointCost,
      clearNeed: true,
      lastUpdatedAt: DateTime.now(),
    );
    rock = _applyMoodChange(rock, rock.moodPercent + moodBoost);

    _save = _save.copyWith(rock: rock);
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
    var rock = _save.rock;

    switch (item) {
      case ShopItem.nutrient:
        if (rock.pebbles < item.price) {
          _lastShopMessage = '돌멩이가 부족해요. (필요: ${item.price})';
          notifyListeners();
          return _lastShopMessage;
        }
        if (rock.activityPoints >= rock.maxActivityPoints) {
          _lastShopMessage = '활동 수치가 이미 가득 차 있어요.';
          notifyListeners();
          return _lastShopMessage;
        }
        rock = rock.copyWith(
          pebbles: rock.pebbles - item.price,
          activityPoints: rock.maxActivityPoints,
          lastUpdatedAt: DateTime.now(),
        );
        _lastShopMessage = '영양제 사용! 활동 수치가 가득 찼어요.';

      case ShopItem.reviveStone:
        if (rock.diamonds < item.price) {
          _lastShopMessage = '다이아가 부족해요. (필요: ${item.price})';
          notifyListeners();
          return _lastShopMessage;
        }
        if (rock.isAlive) {
          _lastShopMessage = '돌이 이미 건강해요. 부활이 필요 없어요.';
          notifyListeners();
          return _lastShopMessage;
        }
        rock = _applyMoodChange(
          rock.copyWith(
            diamonds: rock.diamonds - item.price,
            isAlive: true,
            activityPoints: rock.maxActivityPoints,
            currentNeed: _randomNeed(),
            lastUpdatedAt: DateTime.now(),
          ),
          GameBalance.reviveMoodPercent,
        );
        _lastShopMessage =
            '부활의 돌 사용! 돌이 깨어났어요. (기분 ${GameBalance.reviveMoodPercent.toInt()}%)';
    }

    _save = _save.copyWith(rock: rock);
    notifyListeners();
    await _persist();
    return _lastShopMessage;
  }

  /// 일꾼 고용
  Future<String?> hireWorker() async {
    _lastExplorationMessage = null;

    if (_save.workers.length >= GameBalance.maxWorkers) {
      _lastExplorationMessage = '일꾼은 최대 ${GameBalance.maxWorkers}명까지 고용할 수 있어요.';
      notifyListeners();
      return _lastExplorationMessage;
    }

    if (_save.rock.pebbles < GameBalance.hireWorkerPebblesCost) {
      _lastExplorationMessage =
          '돌멩이가 부족해요. (필요: ${GameBalance.hireWorkerPebblesCost})';
      notifyListeners();
      return _lastExplorationMessage;
    }

    final nextId = _save.workers.isEmpty
        ? 1
        : _save.workers.map((w) => w.id).reduce(max) + 1;

    _save = _save.copyWith(
      rock: _save.rock.copyWith(
        pebbles: _save.rock.pebbles - GameBalance.hireWorkerPebblesCost,
      ),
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

    final mbtiBonus = items.any((e) => e.kind == ItemKind.mbtiLetter);
    final message = mbtiBonus
        ? '탐사 완료! 원석 ${GameBalance.expeditionOreShardCount}개, 돌멩이 ${GameBalance.expeditionPebblesReward}개, 알파벳도 찾았어요!'
        : '탐사 완료! 원석 ${GameBalance.expeditionOreShardCount}개, 돌멩이 ${GameBalance.expeditionPebblesReward}개';

    return (
      items: items,
      pebbles: GameBalance.expeditionPebblesReward,
      message: message,
    );
  }

  void _applyExpeditionReward(
    ({List<InventoryEntry> items, int pebbles, String message}) reward,
  ) {
    var rock = _save.rock.copyWith(
      pebbles: _save.rock.pebbles + reward.pebbles,
    );
    var locker = _save.locker;
    var lockerStoredAt = _save.lockerStoredAt;

    for (final item in reward.items) {
      final result = InventoryLogic.addToLocker(
        locker: locker,
        lockerStoredAt: lockerStoredAt,
        item: item,
      );
      locker = result.locker;
      lockerStoredAt = result.lockerStoredAt;
    }

    _save = _save.copyWith(
      rock: rock,
      locker: locker,
      lockerStoredAt: lockerStoredAt,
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

    if (_save.rock.pebbles < GameBalance.refinePebblesCost) {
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
    );

    _save = _save.copyWith(
      rock: _save.rock.copyWith(
        pebbles: _save.rock.pebbles - GameBalance.refinePebblesCost,
      ),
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

    _save = _save.copyWith(
      inventory: inventory,
      appliedGemId: gem.id,
    );

    _lastSynthesisMessage = '돌이 ${gem.label} 색으로 변했어요!';
    notifyListeners();
    await _persist();
    return _lastSynthesisMessage;
  }

  /// 보관함 → 인벤토리로 옮기기
  Future<String?> claimFromLocker(InventoryEntry entry) async {
    _lastLockerMessage = null;

    if (!_save.locker.any((e) => e.canStackWith(entry))) {
      _lastLockerMessage = '보관함에 해당 아이템이 없어요.';
      notifyListeners();
      return _lastLockerMessage;
    }

    final locker = List<InventoryEntry>.from(_save.locker);
    final idx = locker.indexWhere((e) => e.canStackWith(entry));
    final item = locker.removeAt(idx);

    final result = InventoryLogic.addToInventory(
      inventory: _save.inventory,
      item: item,
    );

    if (!result.success) {
      locker.insert(idx, item);
      _lastLockerMessage = '인벤토리가 가득 찼어요. 칸을 비운 뒤 다시 시도하세요.';
      _save = _save.copyWith(locker: locker);
    } else {
      _lastLockerMessage = '${item.displayName} 을(를) 인벤토리에 넣었어요.';
      _save = _save.copyWith(
        inventory: result.inventory,
        locker: locker,
        clearLockerStoredAt: locker.isEmpty,
      );
    }

    notifyListeners();
    await _persist();
    return _lastLockerMessage;
  }

  Future<void> _persist() async {
    await _firebaseService.saveGameSave(_save);
  }
}
