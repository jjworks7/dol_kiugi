import 'rock_activity.dart';

/// 돌이 말풍선으로 표현하는 욕구
enum RockNeed {
  hot,
  dirty,
  bored,
  tired;

  String get speechText => switch (this) {
        hot => '덥다...',
        dirty => '찝찝해...',
        bored => '기분전환...',
        tired => '힐링...',
      };

  RockActivity get correctActivity => switch (this) {
        hot => RockActivity.swim,
        dirty => RockActivity.bath,
        bored => RockActivity.dance,
        tired => RockActivity.sunbathe,
      };

  String get name => switch (this) {
        hot => 'hot',
        dirty => 'dirty',
        bored => 'bored',
        tired => 'tired',
      };

  static RockNeed? fromName(String? value) {
    if (value == null) return null;
    for (final need in RockNeed.values) {
      if (need.name == value) return need;
    }
    return null;
  }
}
