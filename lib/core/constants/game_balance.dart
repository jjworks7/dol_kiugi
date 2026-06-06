/// 게임 수치 밸런스 — 나중에 이 파일만 조정하면 됩니다.
abstract final class GameBalance {
  static const double moodDecayPerMinute = 1.0;
  static const double moodBoostOnMatch = 10.0;
  static const double moodBoostOnMismatch = 5.0;
  static const int activityPointCost = 1;
  static const double peakMoodThreshold = 80.0;
  static const double grumpyMoodThreshold = 50.0;
  static const Duration moodTickInterval = Duration(seconds: 30);
  static const double rockWanderSpeed = 28.0;
  static const double rockTapMoveSpeed = 120.0;
  static const Duration speechBubbleFeedbackDuration = Duration(seconds: 2);
}
