import 'rock_need.dart';
import 'rock_shape.dart';
import 'rock_state.dart';

/// 유저가 키우는 돌 1마리 데이터
class RockProfile {
  const RockProfile({
    required this.id,
    required this.rockName,
    required this.shape,
    this.moodPercent = 20,
    this.activityPoints = 10,
    this.maxActivityPoints = 10,
    this.isAlive = true,
    this.currentNeed,
    this.lastUpdatedAt,
    this.appliedGemId,
  });

  final String id;
  final String rockName;
  final RockShape shape;
  final double moodPercent;
  final int activityPoints;
  final int maxActivityPoints;
  final bool isAlive;
  final RockNeed? currentNeed;
  final DateTime? lastUpdatedAt;
  final String? appliedGemId;

  bool get isPeakCondition => isAlive && moodPercent >= 80;
  bool get isGrumpy => isAlive && moodPercent < 50;

  RockProfile copyWith({
    String? rockName,
    RockShape? shape,
    double? moodPercent,
    int? activityPoints,
    int? maxActivityPoints,
    bool? isAlive,
    RockNeed? currentNeed,
    bool clearNeed = false,
    DateTime? lastUpdatedAt,
    String? appliedGemId,
    bool clearAppliedGem = false,
  }) {
    return RockProfile(
      id: id,
      rockName: rockName ?? this.rockName,
      shape: shape ?? this.shape,
      moodPercent: moodPercent ?? this.moodPercent,
      activityPoints: activityPoints ?? this.activityPoints,
      maxActivityPoints: maxActivityPoints ?? this.maxActivityPoints,
      isAlive: isAlive ?? this.isAlive,
      currentNeed: clearNeed ? null : (currentNeed ?? this.currentNeed),
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      appliedGemId:
          clearAppliedGem ? null : (appliedGemId ?? this.appliedGemId),
    );
  }

  RockState toRockState({required int pebbles, required int diamonds}) {
    return RockState(
      moodPercent: moodPercent,
      activityPoints: activityPoints,
      maxActivityPoints: maxActivityPoints,
      isAlive: isAlive,
      rockName: rockName,
      currentNeed: currentNeed,
      lastUpdatedAt: lastUpdatedAt,
      pebbles: pebbles,
      diamonds: diamonds,
    );
  }

  static RockProfile fromRockState(RockState state, {RockShape? shape, String? id}) {
    return RockProfile(
      id: id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      rockName: state.rockName,
      shape: shape ?? RockShape.squished1,
      moodPercent: state.moodPercent,
      activityPoints: state.activityPoints,
      maxActivityPoints: state.maxActivityPoints,
      isAlive: state.isAlive,
      currentNeed: state.currentNeed,
      lastUpdatedAt: state.lastUpdatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'rockName': rockName,
        'shape': shape.id,
        'moodPercent': moodPercent,
        'activityPoints': activityPoints,
        'maxActivityPoints': maxActivityPoints,
        'isAlive': isAlive,
        'currentNeed': currentNeed?.name,
        'lastUpdatedAt': lastUpdatedAt?.toIso8601String(),
        'appliedGemId': appliedGemId,
      };

  factory RockProfile.fromMap(Map<String, dynamic> map) {
    return RockProfile(
      id: map['id'] as String? ?? map['rockName'] as String? ?? 'rock',
      rockName: map['rockName'] as String? ?? '돌이',
      shape: RockShape.fromId(map['shape'] as String?) ?? RockShape.squished1,
      moodPercent: (map['moodPercent'] as num?)?.toDouble() ?? 20,
      activityPoints: (map['activityPoints'] as num?)?.toInt() ?? 10,
      maxActivityPoints: (map['maxActivityPoints'] as num?)?.toInt() ?? 10,
      isAlive: map['isAlive'] as bool? ?? true,
      currentNeed: RockNeed.fromName(map['currentNeed'] as String?),
      lastUpdatedAt: _parseDate(map['lastUpdatedAt']),
      appliedGemId: map['appliedGemId'] as String?,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
