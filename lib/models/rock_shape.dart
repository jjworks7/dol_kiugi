/// 돌 외형 — 나중에 아트 에셋으로 교체 가능
enum RockShape {
  squished1,
  squished2,
  squished3;

  String get id => name;

  String get label => switch (this) {
        squished1 => '찌그러진1',
        squished2 => '찌그러진2',
        squished3 => '찌그러진3',
      };

  /// Flame 렌더링용 가로·세로 비율
  (double scaleX, double scaleY) get renderScale => switch (this) {
        squished1 => (1.25, 0.72),
        squished2 => (0.82, 1.15),
        squished3 => (1.1, 0.88),
      };

  static RockShape? fromId(String? id) {
    if (id == null) return null;
    for (final shape in RockShape.values) {
      if (shape.id == id) return shape;
    }
    return null;
  }
}
