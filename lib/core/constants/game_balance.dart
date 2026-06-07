/// 게임 수치 밸런스 — 나중에 이 파일만 조정하면 됩니다.

abstract final class GameBalance {

  /// 1분에 기분 5% 감소
  static const double moodDecayPerMinute = 5.0;

  static const double moodBoostOnMatch = 10.0;

  static const double moodBoostOnMismatch = 5.0;

  static const int activityPointCost = 1;

  static const double peakMoodThreshold = 80.0;

  static const double grumpyMoodThreshold = 50.0;

  static const Duration moodTickInterval = Duration(seconds: 30);

  static const double rockWanderSpeed = 28.0;

  static const double rockTapMoveSpeed = 120.0;

  static const Duration speechBubbleFeedbackDuration = Duration(seconds: 2);



  /// 신규 유저 시작 재화
  static const int startingPebbles = 100;
  static const int startingDiamonds = 100;

  /// 돌 슬롯·이름
  static const int maxRockSlots = 5;
  static const int minRockNameKoreanLength = 2;
  static const int maxRockNameKoreanLength = 6;
  static const int minRockNameEnglishLength = 4;
  static const int maxRockNameEnglishLength = 12;

  /// 레벨·경험치 (UI 미구현 — 임시 표시용)
  static const int placeholderRockLevel = 1;
  static const int placeholderRockExp = 35;
  static const int placeholderRockExpMax = 100;



  /// 상점 가격

  static const int nutrientPebblesCost = 1;

  static const int reviveDiamondCost = 1;



  /// 부활 후 기분

  static const double reviveMoodPercent = 50.0;



  /// 탐사 (테스트용 짧은 시간)

  static const int maxWorkers = 5;

  static const Duration expeditionDuration = Duration(minutes: 2);

  static const int hireWorkerPebblesCost = 5;

  static const Duration lockerDuration = Duration(hours: 24);



  /// 재련

  static const int oreShardsToRefine = 10;

  static const int refinePebblesCost = 3;



  /// 소비·재료 아이템 1칸당 최대 개수

  static const int itemStackUnit = 10;



  /// 가방 인벤토리 그리드 (5열 × 8행 = 40칸 기본)

  static const int storageGridCols = 5;

  static const int inventoryBaseRows = 8;

  static const int inventoryExpansionRows = 1;

  static const int inventoryExpansionSlots =

      storageGridCols * inventoryExpansionRows;

  static const int inventoryBaseSlots = storageGridCols * inventoryBaseRows;

  static const int inventoryExpansionDiamondCost = 5;



  /// 보관함 그리드 (5열 × 10행 = 50칸 기본)

  static const int lockerBaseRows = 10;

  static const int lockerExpansionRows = 1;

  static const int lockerExpansionSlots = storageGridCols * lockerExpansionRows;

  static const int lockerBaseSlots = storageGridCols * lockerBaseRows;

  static const int lockerExpansionDiamondCost = 5;



  /// 탐사 보상

  static const int expeditionOreShardCount = 10;

  static const int expeditionPebblesMin = 1;
  static const int expeditionPebblesMax = 10;

  static const int expeditionMbtiLetterChancePercent = 10;

  static const int expeditionCommonOreChancePercent = 80;



  static int inventoryMaxSlots(int expansionCount) =>

      inventoryBaseSlots + expansionCount * inventoryExpansionSlots;



  static int inventoryGridRows(int expansionCount) =>

      inventoryBaseRows + expansionCount * inventoryExpansionRows;



  static int lockerMaxSlots(int expansionCount) =>

      lockerBaseSlots + expansionCount * lockerExpansionSlots;



  static int lockerGridRows(int expansionCount) =>

      lockerBaseRows + expansionCount * lockerExpansionRows;

}

