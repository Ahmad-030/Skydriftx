import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_models.dart';
import '../utils/game_constants.dart';

class GameEngine extends ChangeNotifier {
  // Screen dimensions set on first frame
  late double screenWidth;
  late double screenHeight;

  GameStatus status = GameStatus.idle;
  late PlayerState player;
  List<Obstacle> obstacles = [];
  List<Cloud> clouds = [];
  int score = 0;
  int highScore = 0;
  int combo = 0;
  bool isNewHighScore = false;
  String? floatingText; // "+3 Perfect!" etc.

  final Random _rng = Random();

  // Tick state
  double _elapsed = 0;

  void init(double w, double h, int savedHigh) {
    screenWidth = w;
    screenHeight = h;
    highScore = savedHigh;
    _resetState();
  }

  void _resetState() {
    player = PlayerState(y: screenHeight / 2);
    obstacles = [];
    clouds = _buildInitialClouds();
    score = 0;
    combo = 0;
    isNewHighScore = false;
    floatingText = null;
    _elapsed = 0;
    status = GameStatus.idle;
    // Spawn first obstacle set
    _spawnObstacles();
  }

  List<Cloud> _buildInitialClouds() {
    return List.generate(5, (i) {
      return Cloud(
        x: _rng.nextDouble() * screenWidth,
        y: _rng.nextDouble() * (screenHeight * 0.5),
        size: 60 + _rng.nextDouble() * 60,
        speed: GameConstants.cloudSpeed * (0.5 + _rng.nextDouble() * 0.5),
      );
    });
  }

  void _spawnObstacles() {
    double startX = screenWidth + 50;
    for (int i = 0; i < 3; i++) {
      _addObstacle(startX + i * GameConstants.obstacleSpacing);
    }
  }

  void _addObstacle(double x) {
    final gap = _currentGap();
    final maxGapTop = screenHeight - GameConstants.groundHeight - gap - 40;
    final gapTop = 40 + _rng.nextDouble() * (maxGapTop - 40).clamp(10, maxGapTop);
    obstacles.add(Obstacle(x: x, gapTop: gapTop, gapHeight: gap));
  }

  double _currentGap() {
    final reduction = score * GameConstants.gapReductionPerScore;
    return (GameConstants.initialGapHeight - reduction)
        .clamp(GameConstants.minGapHeight, GameConstants.initialGapHeight);
  }

  double _currentSpeed() {
    final increase = score * GameConstants.speedIncreasePerScore;
    return (GameConstants.initialObstacleSpeed + increase)
        .clamp(GameConstants.initialObstacleSpeed, GameConstants.maxObstacleSpeed);
  }

  void tap() {
    if (status == GameStatus.gameOver) return;
    if (status == GameStatus.idle) {
      status = GameStatus.playing;
    }
    player.velocity = GameConstants.jumpVelocity;
    notifyListeners();
  }

  void pause() {
    if (status == GameStatus.playing) {
      status = GameStatus.paused;
      notifyListeners();
    }
  }

  void resume() {
    if (status == GameStatus.paused) {
      status = GameStatus.playing;
      notifyListeners();
    }
  }

  void restart(int savedHigh) {
    highScore = savedHigh;
    _resetState();
    notifyListeners();
  }

  /// Called every frame with dt in seconds
  void tick(double dt) {
    if (status != GameStatus.playing) return;
    _elapsed += dt;

    // Clamp dt to avoid spiral of death
    final safeDt = dt.clamp(0.0, 0.05);

    _updatePlayer(safeDt);
    _updateObstacles(safeDt);
    _updateClouds(safeDt);
    _checkCollisions();
    _checkScoring();
    _manageObstacles();

    notifyListeners();
  }

  void _updatePlayer(double dt) {
    player.velocity += GameConstants.gravity * dt;
    player.y += player.velocity * dt;

    // Rotation based on velocity
    final targetRot = (player.velocity / 800).clamp(-0.5, 1.2);
    player.rotation += (targetRot - player.rotation) * 15 * dt;
  }

  void _updateObstacles(double dt) {
    final speed = _currentSpeed();
    for (final obs in obstacles) {
      obs.x -= speed * dt;
    }
  }

  void _updateClouds(double dt) {
    for (final cloud in clouds) {
      cloud.x -= cloud.speed * dt;
      if (cloud.x + cloud.size < 0) {
        cloud.x = screenWidth + 20;
        cloud.y = _rng.nextDouble() * (screenHeight * 0.5);
      }
    }
  }

  void _checkCollisions() {
    final playerX = screenWidth * GameConstants.playerX;
    final r = GameConstants.playerSize / 2 - 4; // slight forgiveness

    final playerLeft = playerX - r;
    final playerRight = playerX + r;
    final playerTop = player.y - r;
    final playerBottom = player.y + r;

    // Ground / ceiling
    if (playerBottom >= screenHeight - GameConstants.groundHeight ||
        playerTop <= 0) {
      _triggerGameOver();
      return;
    }

    for (final obs in obstacles) {
      final obsLeft = obs.x;
      final obsRight = obs.x + GameConstants.obstacleWidth;

      if (playerRight > obsLeft && playerLeft < obsRight) {
        // In horizontal range — check vertical
        if (playerTop < obs.gapTop || playerBottom > obs.gapBottom) {
          _triggerGameOver();
          return;
        }
      }
    }
  }

  void _checkScoring() {
    final playerX = screenWidth * GameConstants.playerX;
    for (final obs in obstacles) {
      final obsMid = obs.x + GameConstants.obstacleWidth / 2;
      if (!obs.scored && obsMid < playerX) {
        obs.scored = true;
        score++;
        combo++;

        // Perfect pass check
        final playerCenterY = player.y;
        final gapCenter = obs.gapCenter;
        final dist = (playerCenterY - gapCenter).abs();
        if (!obs.perfectScored && dist < obs.gapHeight * 0.2) {
          obs.perfectScored = true;
          score += GameConstants.perfectPassBonus;
          floatingText = '✨ Perfect! +${GameConstants.perfectPassBonus}';
        } else if (combo > 0 && combo % GameConstants.comboThreshold == 0) {
          floatingText = '🔥 Combo x$combo!';
        } else {
          floatingText = null;
        }
      }
    }
  }

  void _manageObstacles() {
    obstacles.removeWhere((o) => o.x + GameConstants.obstacleWidth < -20);

    if (obstacles.isNotEmpty) {
      final lastX = obstacles.map((o) => o.x).reduce(max);
      while (obstacles.length < 4) {
        _addObstacle(lastX + GameConstants.obstacleSpacing);
      }
    } else {
      _spawnObstacles();
    }
  }

  void _triggerGameOver() {
    status = GameStatus.gameOver;
    if (score > highScore) {
      highScore = score;
      isNewHighScore = true;
    }
    notifyListeners();
  }
}
