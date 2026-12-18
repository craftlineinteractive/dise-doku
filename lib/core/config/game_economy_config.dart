/// One place for every economy, hearts and progression number.
abstract final class GameEconomyConfig {
  // Profile
  static const int schemaVersion = 4;
  static const int starterCoins = 100;
  static const int starterUndo = 3;
  static const int starterClearDecoys = 1;
  static const int starterReveal = 1;
  static const int maxStarsPerLevel = 3;
  static const int totalLevels = 10000;

  // Boosters (prices in coins)
  static const int priceUndo = 50;
  static const int priceClearDecoys = 80;
  static const int priceReveal = 80;

  // Hearts
  static const int maxHearts = 5;
  static const Duration heartRefillInterval = Duration(minutes: 30);
  static const int heartRefillPrice = 90;

  /// Levels below this one have unlimited moves and never cost a heart.
  static const int firstHeartLevel = 11;

  // Chests
  static const int firstChestLevel = 20;
  static const int levelsPerChest = 10;

  // Storage
  static const Duration writeDebounce = Duration(milliseconds: 400);
  static const int recentGrantsLimit = 20;
  static const int processedPurchasesLimit = 200;
  static const int maxCorruptFilesKept = 3;
}
