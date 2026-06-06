/// 게임 수치 밸런스 — 나중에 이 파일만 조정하면 됩니다.
abstract final class GameBalance {
  /// 테스트용: 1분에 기분 20% 감소
  static const double moodDecayPerMinute = 20.0;
  static const double moodBoostOnMatch = 10.0;
  static const double moodBoostOnMismatch = 5.0;
  static const int activityPointCost = 1;
  static const double peakMoodThreshold = 80.0;
  static const double grumpyMoodThreshold = 50.0;
  static const Duration moodTickInterval = Duration(seconds: 30);
  static const double rockWanderSpeed = 28.0;
  static const double rockTapMoveSpeed = 120.0;
  static const Duration speechBubbleFeedbackDuration = Duration(seconds: 2);

  /// 테스트 계정 시작 재화
  static const int startingPebbles = 50;
  static const int startingDiamonds = 10;

  /// 상점 가격
  static const int nutrientPebblesCost = 1;
  static const int reviveDiamondCost = 1;

  /// 부활 후 기분
  static const double reviveMoodPercent = 50.0;

  /// 탐사·인벤토리 (테스트용 짧은 시간)
  static const int maxWorkers = 5;
  static const int inventorySlots = 20;
  static const int oreShardsToRefine = 10;
  static const int refinePebblesCost = 3;
  static const Duration expeditionDuration = Duration(minutes: 2);
  static const int hireWorkerPebblesCost = 5;
  static const Duration lockerDuration = Duration(hours: 24);

  /// 소비·재료 아이템 1칸당 최대 개수
  static const int itemStackUnit = 10;

  /// 탐사 보상
  static const int expeditionOreShardCount = 10;
  static const int expeditionPebblesReward = 10;
  static const int expeditionMbtiLetterChancePercent = 10;

  /// 원석 종류별 드롭 확률
  static const int expeditionCommonOreChancePercent = 80;
}
