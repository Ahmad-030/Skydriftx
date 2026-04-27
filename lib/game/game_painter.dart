import 'dart:math';
import 'package:flutter/material.dart';
import '../game/game_engine.dart';
import '../models/game_models.dart';
import '../utils/game_constants.dart';
import '../utils/app_theme.dart';

class GamePainter extends CustomPainter {
  final GameEngine engine;

  GamePainter(this.engine) : super(repaint: engine);

  @override
  void paint(Canvas canvas, Size size) {
    _drawSky(canvas, size);
    _drawClouds(canvas, size);
    _drawGround(canvas, size);
    _drawObstacles(canvas, size);
    _drawPlayer(canvas, size);
  }

  void _drawSky(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFBBDEFB), Color(0xFFE3F2FD)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  void _drawClouds(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.85);
    for (final cloud in engine.clouds) {
      _drawCloud(canvas, cloud.x, cloud.y, cloud.size, paint);
    }
  }

  void _drawCloud(Canvas canvas, double x, double y, double size, Paint paint) {
    final r = size / 2;
    canvas.drawCircle(Offset(x + r, y + r * 0.6), r * 0.7, paint);
    canvas.drawCircle(Offset(x + r * 1.6, y + r * 0.5), r * 0.85, paint);
    canvas.drawCircle(Offset(x + r * 0.5, y + r * 0.8), r * 0.6, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y + r * 0.5, size, r * 0.7),
        const Radius.circular(20),
      ),
      paint,
    );
  }

  void _drawGround(Canvas canvas, Size size) {
    final groundY = size.height - GameConstants.groundHeight;

    // Grass strip
    final grassPaint = Paint()..color = const Color(0xFF81C784);
    canvas.drawRect(
      Rect.fromLTWH(0, groundY, size.width, 18),
      grassPaint,
    );

    // Ground fill
    final groundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFA5D6A7), Color(0xFF66BB6A)],
      ).createShader(
          Rect.fromLTWH(0, groundY, size.width, GameConstants.groundHeight.toDouble()));
    canvas.drawRect(
      Rect.fromLTWH(0, groundY + 18, size.width, size.height),
      groundPaint,
    );
  }

  void _drawObstacles(Canvas canvas, Size size) {
    final groundY = size.height - GameConstants.groundHeight;

    for (final obs in engine.obstacles) {
      _drawPipe(canvas, obs.x, 0, obs.gapTop, isTop: true, groundY: groundY);
      _drawPipe(canvas, obs.x, obs.gapBottom, groundY, isTop: false, groundY: groundY);
    }
  }

  void _drawPipe(Canvas canvas, double x, double top, double bottom,
      {required bool isTop, required double groundY}) {
    if (bottom <= top) return;
    final w = GameConstants.obstacleWidth;

    // Main pipe body gradient
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF42A5F5),
          const Color(0xFF1565C0),
          const Color(0xFF42A5F5),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(x, top, w, bottom - top));

    final rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(x + 3, top, w - 6, bottom - top),
      const Radius.circular(6),
    );
    canvas.drawRRect(rr, bodyPaint);

    // Pipe cap
    final capH = 22.0;
    final capY = isTop ? bottom - capH : top;
    final capPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF64B5F6),
          const Color(0xFF0D47A1),
          const Color(0xFF64B5F6),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(x, capY, w, capH));

    final capRR = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, capY, w, capH),
      const Radius.circular(8),
    );
    canvas.drawRRect(capRR, capPaint);

    // Shine
    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.25)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(x + 14, top + 10),
      Offset(x + 14, bottom - 10),
      shinePaint,
    );
  }

  void _drawPlayer(Canvas canvas, Size size) {
    final px = size.width * GameConstants.playerX;
    final py = engine.player.y;
    final rot = engine.player.rotation;
    final r = GameConstants.playerSize / 2;

    canvas.save();
    canvas.translate(px, py);
    canvas.rotate(rot);

    // Body
    final bodyPaint = Paint()..color = const Color(0xFFFF6B35);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 1.5),
      bodyPaint,
    );

    // Wing
    final wingPaint = Paint()..color = const Color(0xFFFFCC02);
    final wingPath = Path()
      ..moveTo(-r * 0.3, -r * 0.2)
      ..lineTo(-r * 1.1, -r * 0.9)
      ..lineTo(-r * 0.1, r * 0.2)
      ..close();
    canvas.drawPath(wingPath, wingPaint);

    // Eye
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(r * 0.5, -r * 0.15), r * 0.32, eyePaint);
    final pupilPaint = Paint()..color = const Color(0xFF0D1B2A);
    canvas.drawCircle(Offset(r * 0.6, -r * 0.12), r * 0.18, pupilPaint);

    // Beak
    final beakPaint = Paint()..color = const Color(0xFFFFB300);
    final beakPath = Path()
      ..moveTo(r * 0.85, -r * 0.05)
      ..lineTo(r * 1.35, r * 0.1)
      ..lineTo(r * 0.85, r * 0.25)
      ..close();
    canvas.drawPath(beakPath, beakPaint);

    // Trail dots
    final trailPaint = Paint()..color = const Color(0xFFFF6B35).withOpacity(0.25);
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(
        Offset(-r * 0.5 * i, 0),
        r * 0.2 * (1 - i * 0.2),
        trailPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(GamePainter oldDelegate) => true;
}
