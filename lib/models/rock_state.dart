import '../core/constants/game_balance.dart';
import 'rock_need.dart';

/// 돌 + 재화 상태 (Firebase에 함께 저장)
class RockState {
  const RockState({
    this.moodPercent = 20,
    this.activityPoints = 10,
    this.maxActivityPoints = 10,
    this.isAlive = true,
    this.rockName = '돌이',
    this.currentNeed,
    this.lastUpdatedAt,
    this.pebbles = GameBalance.startingPebbles,
    this.diamonds = GameBalance.startingDiamonds,
  });

  final double moodPercent;
  final int activityPoints;
  final int maxActivityPoints;
  final bool isAlive;
  final String rockName;
  final RockNeed? currentNeed;
  final DateTime? lastUpdatedAt;
  final int pebbles;
  final int diamonds;

  bool get isPeakCondition => isAlive && moodPercent >= 80;
  bool get isGrumpy => isAlive && moodPercent < 50;
  bool get canPerformActivity => isAlive && activityPoints > 0;

  RockState copyWith({
    double? moodPercent,
    int? activityPoints,
    int? maxActivityPoints,
    bool? isAlive,
    String? rockName,
    RockNeed? currentNeed,
    bool clearNeed = false,
    DateTime? lastUpdatedAt,
    int? pebbles,
    int? diamonds,
  }) {
    return RockState(
      moodPercent: moodPercent ?? this.moodPercent,
      activityPoints: activityPoints ?? this.activityPoints,
      maxActivityPoints: maxActivityPoints ?? this.maxActivityPoints,
      isAlive: isAlive ?? this.isAlive,
      rockName: rockName ?? this.rockName,
      currentNeed: clearNeed ? null : (currentNeed ?? this.currentNeed),
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      pebbles: pebbles ?? this.pebbles,
      diamonds: diamonds ?? this.diamonds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'moodPercent': moodPercent,
      'activityPoints': activityPoints,
      'maxActivityPoints': maxActivityPoints,
      'isAlive': isAlive,
      'rockName': rockName,
      'currentNeed': currentNeed?.name,
      'lastUpdatedAt': lastUpdatedAt?.toIso8601String(),
      'pebbles': pebbles,
      'diamonds': diamonds,
    };
  }

  factory RockState.fromMap(Map<String, dynamic> map) {
    return RockState(
      moodPercent: (map['moodPercent'] as num?)?.toDouble() ?? 20,
      activityPoints: (map['activityPoints'] as num?)?.toInt() ?? 10,
      maxActivityPoints: (map['maxActivityPoints'] as num?)?.toInt() ?? 10,
      isAlive: map['isAlive'] as bool? ?? true,
      rockName: map['rockName'] as String? ?? '돌이',
      currentNeed: RockNeed.fromName(map['currentNeed'] as String?),
      lastUpdatedAt: _parseDate(map['lastUpdatedAt']),
      pebbles: (map['pebbles'] as num?)?.toInt() ?? GameBalance.startingPebbles,
      diamonds: (map['diamonds'] as num?)?.toInt() ?? GameBalance.startingDiamonds,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
