/// 탐사 일꾼
class Worker {
  const Worker({
    required this.id,
    this.level = 1,
    this.expeditionEndAt,
  });

  final int id;
  final int level;
  final DateTime? expeditionEndAt;

  bool get isExploring {
    if (expeditionEndAt == null) return false;
    return DateTime.now().isBefore(expeditionEndAt!);
  }

  bool get hasFinishedExpedition {
    if (expeditionEndAt == null) return false;
    return !DateTime.now().isBefore(expeditionEndAt!);
  }

  bool get isIdle => expeditionEndAt == null;

  Worker copyWith({
    int? level,
    DateTime? expeditionEndAt,
    bool clearExpedition = false,
  }) {
    return Worker(
      id: id,
      level: level ?? this.level,
      expeditionEndAt:
          clearExpedition ? null : (expeditionEndAt ?? this.expeditionEndAt),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'level': level,
        'expeditionEndAt': expeditionEndAt?.toIso8601String(),
      };

  factory Worker.fromMap(Map<String, dynamic> map) {
    return Worker(
      id: (map['id'] as num).toInt(),
      level: (map['level'] as num?)?.toInt() ?? 1,
      expeditionEndAt: _parseDate(map['expeditionEndAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
