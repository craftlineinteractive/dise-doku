/// Every number of the level map lives here. No magic numbers elsewhere.
abstract final class MapConfig {
  // Grid
  static const int levelsPerSection = 100;
  static const int totalLevels = 10000;
  static const int sections = 100;
  static const int levelsPerChunk = 10;
  static const int chunksPerSection = 10;
  static const int chunkCount = 1000;

  // Geometry (dp)
  static const double verticalStep = 92;
  static const double chunkHeight = verticalStep * levelsPerChunk;
  static const double totalHeight = verticalStep * totalLevels;
  static const double startCapHeight = 280;
  static const double topCapHeight = 320;
  static const double waveAmplitude = 0.30;
  static const double waveFrequency = 0.62;
  static const double waveVariation = 0.035;
  static const double variationFrequency = 1.73;
  static const double phaseStep = 0.37;
  static const double variationPhaseStep = 0.41;
  static const double marginRatio = 0.10;

  // Scroll and camera
  static const double viewportTargetRatio = 0.62;
  static const double cacheExtent = chunkHeight * 1.15;
  static const double goToCurrentDurationMs = 400;
  static const double goToCurrentEdgeTop = 96;
  static const double goToCurrentEdgeBottom = 220;
  static const double cameraLagMs = 100;

  // Road
  static const double pathWidth = 34;
  static const double pathInnerWidth = 6;
  static const double pathDash = 18;
  static const double pathGap = 16;
  static const double roadClearanceForDecor = 58;
  static const double roadClearanceForAvatar = 0;

  // Node
  static const double nodeSize = 56;
  static const double nodeTapSize = 64;
  static const double nodeCurrentScale = 1.12;
  static const double nodeRingWidth = 5;
  static const double starSize = 14;
  static const double starSpacing = 2;
  static const double chestBadgeSize = 20;
  static const double lockSize = 14;
  static const int maxStars = 3;
  static const double nodeShakeDurationMs = 320;
  static const double nodeShakeDistance = 7;
  static const double nodePopDurationMs = 260;
  static const double starPopStaggerMs = 70;

  // Idle motion
  static const double pulsePeriodMs = 1400;
  static const double pulseRingGrowth = 10;
  static const double bobPeriodMs = 1300;
  static const double bobHeight = 3;
  static const double arrowBobHeight = 5;

  // Avatar walk
  static const double avatarSize = 42;
  static const double avatarShadowWidth = 30;
  static const double avatarShadowHeight = 9;
  static const double hopDurationMs = 320;
  static const double hopHeight = 14;
  static const double hopSquash = 0.10;
  static const int maxWalkHops = 6;

  // Section unlock
  static const double gateHeight = 112;
  static const double gateWidth = 168;
  static const double gateSlideMs = 450;
  static const double gateSlideDistance = 44;
  static const double sectionScrollMs = 360;
  static const double bannerInMs = 300;
  static const double bannerHoldMs = 1600;
  static const double bannerOutMs = 250;
  static const double bannerHeight = 74;
  static const double confettiCount = 22;
  static const double confettiMs = 1300;

  // Decor
  static const int maxDecorShapes = 14;
  static const double decorNodeClearance = 16;
  static const int pictureCacheLimit = 12;
  static const int decorSeedSalt = 7919;

  // Header
  static const double progressPillHeight = 30;

  // Lucky spots
  static const int luckySpotsPerSection = 3;
  static const int luckySpotRewardCoins = 30;
  static const int luckySpotBigRewardCoins = 60;
  static const int luckySpotBigEverySections = 10;
  static const int luckySpotFirstSegment = 5;
  static const int luckySpotLastSegment = 93;
  static const int luckySpotMinGap = 2;
  static const double luckySpotVisualSize = 26;
  static const double luckySpotTapSize = 48;
  static const double luckySpotCollectMs = 520;
  static const double luckySpotFloatMs = 760;
  static const double luckySpotSparkleCount = 10;
  static const double luckySpotDimOpacity = 0.35;

  /// Reward for a section's lucky spot.
  static int luckySpotReward(int section) =>
      section % luckySpotBigEverySections == 0
          ? luckySpotBigRewardCoins
          : luckySpotRewardCoins;
}
