import 'dart:ui';

import '../utils/game_constants.dart';


class PlayerState {
  double y; // center y in pixels
  double velocity; // pixels/s (positive = down)
  double rotation; // radians

  PlayerState({required this.y, this.velocity = 0, this.rotation = 0});

  PlayerState copyWith({double? y, double? velocity, double? rotation}) =>
      PlayerState(
        y: y ?? this.y,
        velocity: velocity ?? this.velocity,
        rotation: rotation ?? this.rotation,
      );
}

class Obstacle {
  double x; // left edge in pixels
  double gapTop; // y of top of gap
  double gapHeight;
  bool scored;
  bool perfectScored;

  Obstacle({
    required this.x,
    required this.gapTop,
    required this.gapHeight,
    this.scored = false,
    this.perfectScored = false,
  });

  double get gapBottom => gapTop + gapHeight;
  double get gapCenter => gapTop + gapHeight / 2;

  Rect get topRect => Rect.fromLTRB(x, 0, x + GameConstants.obstacleWidth, gapTop);
  Rect get bottomRect =>
      Rect.fromLTRB(x, gapBottom, x + GameConstants.obstacleWidth, 9999);
}

class Cloud {
  double x;
  double y;
  double size;
  double speed;

  Cloud({required this.x, required this.y, required this.size, required this.speed});
}

enum GameStatus { idle, playing, paused, gameOver }
