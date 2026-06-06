import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/constants/game_balance.dart';
import '../models/rock_activity.dart';
import '../models/rock_need.dart';
import '../models/rock_state.dart';
import '../services/firebase_service.dart';

/// 돌 상태·기분·활동·말풍선을 관리하는 Provider
class RockProvider extends ChangeNotifier {
  RockProvider({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService.instance;

  final FirebaseService _firebaseService;
  final _random = Random();

  RockState _state = const RockState();
  bool _isLoading = true;
  bool _loopStarted = false;
  Timer? _moodTimer;
  Timer? _feedbackTimer;
  String? _bubbleFeedback;
  String? _lastActivityMessage;

  RockState get state => _state;
  bool get isLoading => _isLoading;
  String? get lastActivityMessage => _lastActivityMessage;

  double get moodPercent => _state.moodPercent;
  int get activityPoints => _state.activityPoints;
  int get maxActivityPoints => _state.maxActivityPoints;
  bool get isAlive => _state.isAlive;
  String get rockName => _state.rockName;
  RockNeed? get currentNeed => _state.currentNeed;

  /// 말풍선에 표시할 텍스트 (null이면 말풍선 숨김)
  String? get bubbleText {
    if (!_state.isAlive) return 'zzz... 휴면 중';
    if (_isPeakMood) return null;
    if (_bubbleFeedback != null) return _bubbleFeedback;
    return _state.currentNeed?.speechText;
  }

  bool get showSpeechBubble => bubbleText != null;

  bool get _isPeakMood =>
      _state.moodPercent >= GameBalance.peakMoodThreshold;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    final saved = await _firebaseService.loadRockState();
    if (saved != null) {
      _state = _syncNeedForMood(_applyOfflineMoodDecay(saved));
    } else {
      _state = _syncNeedForMood(
        _state.copyWith(lastUpdatedAt: DateTime.now()),
      );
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
  }

  @override
  void dispose() {
    _moodTimer?.cancel();
    _feedbackTimer?.cancel();
    super.dispose();
  }

  RockState _applyOfflineMoodDecay(RockState saved) {
    if (!saved.isAlive) return saved;

    final last = saved.lastUpdatedAt ?? DateTime.now();
    final elapsedMinutes = DateTime.now().difference(last).inMinutes;
    if (elapsedMinutes <= 0) {
      return saved.copyWith(lastUpdatedAt: DateTime.now());
    }

    final decay = elapsedMinutes * GameBalance.moodDecayPerMinute;
    return _applyMoodChange(
      saved.copyWith(lastUpdatedAt: DateTime.now()),
      saved.moodPercent - decay,
    );
  }

  void _tickMood(double amount) {
    if (!_state.isAlive) return;

    final wasPeak = _isPeakMood;
    _state = _syncNeedForMood(
      _applyMoodChange(
        _state,
        _state.moodPercent - amount,
        updateTimestamp: true,
      ),
    );

    if (!wasPeak && _isPeakMood) {
      _clearBubbleFeedback();
    }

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

  RockState _syncNeedForMood(RockState state) {
    if (!state.isAlive || state.moodPercent >= GameBalance.peakMoodThreshold) {
      return state.copyWith(clearNeed: true);
    }
    if (state.currentNeed == null && _bubbleFeedback == null) {
      return state.copyWith(currentNeed: _randomNeed());
    }
    return state;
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

      if (_state.isAlive && !_isPeakMood) {
        _state = _state.copyWith(currentNeed: _randomNeed());
      } else {
        _state = _state.copyWith(clearNeed: true);
      }

      notifyListeners();
      _persist();
    });
  }

  /// 활동 버튼을 눌렀을 때
  Future<String?> performActivity(RockActivity activity) async {
    _lastActivityMessage = null;

    if (!_state.isAlive) {
      _lastActivityMessage = '돌이 휴면 상태예요. 2단계에서 부활할 수 있어요.';
      notifyListeners();
      return _lastActivityMessage;
    }

    if (_state.activityPoints <= 0) {
      _lastActivityMessage = '활동 수치가 없어요. 상점에서 영양제로 충전하세요.';
      notifyListeners();
      return _lastActivityMessage;
    }

    final need = _state.currentNeed;
    final isMatch = need != null && need.correctActivity == activity;
    final moodBoost = isMatch
        ? GameBalance.moodBoostOnMatch
        : GameBalance.moodBoostOnMismatch;

    var next = _state.copyWith(
      activityPoints: _state.activityPoints - GameBalance.activityPointCost,
      clearNeed: true,
      lastUpdatedAt: DateTime.now(),
    );
    next = _applyMoodChange(next, next.moodPercent + moodBoost);

    _state = next;
    _bubbleFeedback = isMatch
        ? activity.successMessage
        : '원하던 게 이게 아닌데...';

    _scheduleAfterFeedback();

    notifyListeners();
    await _persist();
    return null;
  }

  Future<void> _persist() async {
    await _firebaseService.saveRockState(_state);
  }
}
