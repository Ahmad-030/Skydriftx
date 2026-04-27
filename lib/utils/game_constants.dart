class GameConstants {
  // Physics
  static const double gravity = 1800.0; // pixels/s²
  static const double jumpVelocity = -520.0; // pixels/s (negative = up)

  // Player
  static const double playerX = 0.25; // fractional x position
  static const double playerSize = 44.0;

  // Obstacles
  static const double obstacleWidth = 68.0;
  static const double initialGapHeight = 200.0;
  static const double minGapHeight = 130.0;
  static const double gapReductionPerScore = 0.6; // pixels per point
  static const double initialObstacleSpeed = 220.0; // pixels/s
  static const double maxObstacleSpeed = 480.0;
  static const double speedIncreasePerScore = 1.8;
  static const double obstacleSpacing = 280.0;

  // Scoring
  static const int perfectPassBonus = 3;
  static const int comboThreshold = 5; // obstacles for combo

  // Visual
  static const double cloudSpeed = 40.0;
  static const int groundHeight = 80;
}
