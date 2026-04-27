import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../game/game_engine.dart';
import '../game/game_painter.dart';
import '../models/game_models.dart';
import '../utils/app_theme.dart';
import '../utils/game_constants.dart';
import '../utils/music_manager.dart';
import '../utils/sfx_manager.dart';
import '../utils/score_manager.dart';
import 'highscore_screen.dart';
import 'menu_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late GameEngine _engine;
  Ticker? _ticker;
  Duration? _lastTick;
  bool _engineReady = false;
  int _savedHigh = 0;

  // Lottie trigger flags
  bool _showGameOverLottie = false;
  bool _showComboLottie = false;
  bool _showWinLottie = false;
  int _lastCombo = 0;
  GameStatus _lastStatus = GameStatus.idle;

  @override
  void initState() {
    super.initState();
    _engine = GameEngine();
    _loadAndStart();
  }

  Future<void> _loadAndStart() async {
    _savedHigh = await ScoreManager.getHighScore();
    if (mounted) setState(() {});
  }

  void _initEngine(Size size) {
    if (_engineReady) return;
    _engineReady = true;
    _engine.init(size.width, size.height, _savedHigh);
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastTick == null
        ? 0.0
        : (elapsed - _lastTick!).inMicroseconds / 1e6;
    _lastTick = elapsed;
    _engine.tick(dt);

    // Detect game over transition
    if (_engine.status == GameStatus.gameOver &&
        _lastStatus != GameStatus.gameOver) {
      ScoreManager.submitScore(_engine.score);
      _engine.isNewHighScore = false;
      MusicManager.instance.pause();
      SfxManager.instance.playLose();
      setState(() => _showGameOverLottie = true);
      // Auto-hide lottie after 2s
      Future.delayed(const Duration(seconds: 2),
              () { if (mounted) setState(() => _showGameOverLottie = false); });

      // Show win confetti if new high score
      if (_engine.score > 0 && _engine.score >= _savedHigh) {
        setState(() => _showWinLottie = true);
        SfxManager.instance.playWin();
        Future.delayed(const Duration(seconds: 3),
                () { if (mounted) setState(() => _showWinLottie = false); });
      }
    }

    // Detect combo increase
    if (_engine.combo > _lastCombo && _engine.combo >= 3) {
      SfxManager.instance.playCombo();
      setState(() => _showComboLottie = true);
      Future.delayed(const Duration(milliseconds: 600),
              () { if (mounted) setState(() => _showComboLottie = false); });
    }
    _lastCombo = _engine.combo;
    _lastStatus = _engine.status;
  }

  void _onTap() {
    SfxManager.instance.playPop();
    _engine.tap();
  }

  void _pauseGame() {
    _engine.pause();
    MusicManager.instance.pause();
    SfxManager.instance.playSwap();
  }

  void _resumeGame() {
    _engine.resume();
    MusicManager.instance.resume();
    SfxManager.instance.playPop();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _engine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          _initEngine(size);

          return GestureDetector(
            onTapDown: (_) => _onTap(),
            child: Stack(
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: GamePainter(_engine),
                    size: size,
                  ),
                ),

                _buildHUD(),

                // ── Combo Lottie burst (centre-screen) ──────────────────
                if (_showComboLottie)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: Lottie.asset(
                          'assets/lottie/combo_burst.json',
                          width: 180,
                          height: 180,
                          repeat: false,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                // ── Win confetti (full screen) ───────────────────────────
                if (_showWinLottie)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Lottie.asset(
                        'assets/lottie/win_confetti.json',
                        fit: BoxFit.cover,
                        repeat: false,
                      ),
                    ),
                  ),

                // Idle hint
                ListenableBuilder(
                  listenable: _engine,
                  builder: (_, __) {
                    if (_engine.status != GameStatus.idle) {
                      return const SizedBox.shrink();
                    }
                    return Positioned.fill(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 80),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 28, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.85),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primary.withOpacity(0.2),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Text('👆',
                                    style: const TextStyle(fontSize: 36))
                                    .animate(onPlay: (c) => c.repeat())
                                    .moveY(begin: 0, end: -12, duration: 700.ms)
                                    .then()
                                    .moveY(begin: -12, end: 0, duration: 700.ms),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap to Start!',
                                  style: GoogleFonts.bangers(
                                    fontSize: 28,
                                    color: AppTheme.primaryDark,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: 600.ms).scale(
                              begin: const Offset(0.85, 0.85)),
                        ],
                      ),
                    );
                  },
                ),

                // Pause overlay
                ListenableBuilder(
                  listenable: _engine,
                  builder: (_, __) {
                    if (_engine.status != GameStatus.paused) {
                      return const SizedBox.shrink();
                    }
                    return _PauseOverlay(
                      onResume: _resumeGame,
                      onRestart: () => _restartGame(),
                      onHome: () => _goHome(),
                    );
                  },
                ),

                // Game Over overlay (with Lottie)
                ListenableBuilder(
                  listenable: _engine,
                  builder: (_, __) {
                    if (_engine.status != GameStatus.gameOver) {
                      return const SizedBox.shrink();
                    }
                    return _GameOverOverlay(
                      score: _engine.score,
                      best: _engine.highScore,
                      showLottie: _showGameOverLottie,
                      onRetry: () => _restartGame(),
                      onHome: () => _goHome(),
                      onHighScore: () => _goHighScore(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHUD() {
    return ListenableBuilder(
      listenable: _engine,
      builder: (_, __) {
        if (_engine.status == GameStatus.gameOver ||
            _engine.status == GameStatus.paused) {
          return const SizedBox.shrink();
        }
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Score
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.15),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Text('🏅', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(
                        '${_engine.score}',
                        style: GoogleFonts.bangers(
                          fontSize: 26,
                          letterSpacing: 1.5,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),

                // Floating text / combo
                if (_engine.floatingText != null)
                  Flexible(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.gold.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _engine.floatingText!,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: GoogleFonts.bangers(
                          fontSize: 18,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 200.ms)
                      .scale(begin: const Offset(0.7, 0.7)),

                // Pause button
                GestureDetector(
                  onTap: () {
                    if (_engine.status == GameStatus.playing) _pauseGame();
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withOpacity(0.15),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.pause_rounded,
                        color: AppTheme.primaryDark),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _restartGame() async {
    _savedHigh = await ScoreManager.getHighScore();
    _engine.restart(_savedHigh);
    _lastTick = null;
    _lastStatus = GameStatus.idle;
    _lastCombo = 0;
    _showGameOverLottie = false;
    _showComboLottie = false;
    _showWinLottie = false;
    SfxManager.instance.playPop();
    MusicManager.instance.resume();
  }

  void _goHome() {
    MusicManager.instance.resume();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MenuScreen()),
          (r) => false,
    );
  }

  void _goHighScore() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const HighScoreScreen()),
    );
  }
}

// ─── Pause Overlay ────────────────────────────────────────────────────────────
class _PauseOverlay extends StatefulWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const _PauseOverlay({
    required this.onResume,
    required this.onRestart,
    required this.onHome,
  });

  @override
  State<_PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<_PauseOverlay> {
  bool _musicEnabled = true;
  bool _sfxEnabled = true;

  @override
  void initState() {
    super.initState();
    _musicEnabled = MusicManager.instance.isEnabled;
    _sfxEnabled = SfxManager.instance.isEnabled;
  }

  Future<void> _toggleMusic() async {
    await MusicManager.instance.toggle();
    setState(() => _musicEnabled = MusicManager.instance.isEnabled);
  }

  Future<void> _toggleSfx() async {
    await SfxManager.instance.toggle();
    setState(() => _sfxEnabled = SfxManager.instance.isEnabled);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.45),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('⏸', style: const TextStyle(fontSize: 48))
                  .animate()
                  .scale(
                  begin: const Offset(0.5, 0.5),
                  duration: 400.ms,
                  curve: Curves.elasticOut),
              const SizedBox(height: 8),
              Text(
                'Paused',
                style: GoogleFonts.bangers(
                  fontSize: 36,
                  color: AppTheme.primaryDark,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 28),
              _overlayBtn(
                  '▶️  Resume', AppTheme.primary, Colors.white, widget.onResume),
              const SizedBox(height: 12),
              _overlayBtn('🔄  Restart', AppTheme.accent, Colors.white,
                  widget.onRestart),
              const SizedBox(height: 12),
              _overlayBtn(
                _musicEnabled ? '🎵  Music On' : '🔇  Music Off',
                _musicEnabled ? AppTheme.skyMid : AppTheme.border,
                _musicEnabled ? AppTheme.primaryDark : AppTheme.textLight,
                _toggleMusic,
              ),
              const SizedBox(height: 12),
              _overlayBtn(
                _sfxEnabled ? '🔔  SFX On' : '🔕  SFX Off',
                _sfxEnabled ? AppTheme.skyMid : AppTheme.border,
                _sfxEnabled ? AppTheme.primaryDark : AppTheme.textLight,
                _toggleSfx,
              ),
              const SizedBox(height: 12),
              _overlayBtn(
                  '🏠  Main Menu', AppTheme.cardBg, AppTheme.textDark, widget.onHome),
            ],
          ),
        ).animate().scale(
            begin: const Offset(0.85, 0.85),
            duration: 350.ms,
            curve: Curves.easeOutBack),
      ),
    );
  }

  Widget _overlayBtn(
      String label, Color bg, Color fg, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation:
          bg == AppTheme.cardBg || bg == AppTheme.border ? 0 : 4,
          shadowColor: bg.withOpacity(0.4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(
          label,
          style: GoogleFonts.bangers(
              fontSize: 20, letterSpacing: 1.5),
        ),
      ),
    );
  }
}

// ─── Game Over Overlay ────────────────────────────────────────────────────────
class _GameOverOverlay extends StatelessWidget {
  final int score;
  final int best;
  final bool showLottie;
  final VoidCallback onRetry;
  final VoidCallback onHome;
  final VoidCallback onHighScore;

  const _GameOverOverlay({
    required this.score,
    required this.best,
    required this.showLottie,
    required this.onRetry,
    required this.onHome,
    required this.onHighScore,
  });

  @override
  Widget build(BuildContext context) {
    final isNewBest = score >= best && score > 0;

    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppTheme.danger.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Game Over Lottie OR emoji ──────────────────────────────
              SizedBox(
                height: 80,
                child: showLottie
                    ? Lottie.asset(
                  'assets/lottie/game_over.json',
                  repeat: false,
                  fit: BoxFit.contain,
                )
                    : const Text('💥', style: TextStyle(fontSize: 52)),
              ).animate().shake(hz: 3, duration: 500.ms),
              const SizedBox(height: 4),
              Text(
                'Game Over',
                style: GoogleFonts.bangers(
                  fontSize: 38,
                  color: AppTheme.danger,
                  letterSpacing: 3,
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

              const SizedBox(height: 20),

              Row(
                children: [
                  _ScoreCard(
                      label: 'Score',
                      value: score,
                      color: AppTheme.primary,
                      emoji: '🏅'),
                  const SizedBox(width: 12),
                  _ScoreCard(
                      label: 'Best',
                      value: best,
                      color: AppTheme.gold,
                      emoji: '🏆'),
                ],
              ).animate().slideY(
                  begin: 0.3, delay: 300.ms, duration: 400.ms).fadeIn(delay: 300.ms),

              if (isNewBest) ...[
                const SizedBox(height: 14),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.gold, width: 1.5),
                  ),
                  child: Text(
                    '🎉 New High Score!',
                    style: GoogleFonts.bangers(
                      fontSize: 22,
                      color: AppTheme.gold,
                      letterSpacing: 2,
                    ),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .tint(
                    color: AppTheme.gold.withOpacity(0.1),
                    duration: 800.ms),
              ],

              const SizedBox(height: 24),

              _overlayBtn('🔄  Retry', AppTheme.primary, Colors.white, onRetry),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _overlayBtnSmall(
                        '🏠 Home', AppTheme.cardBg, AppTheme.textDark, onHome),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _overlayBtnSmall('🏆 Scores', AppTheme.skyMid,
                        AppTheme.primaryDark, onHighScore),
                  ),
                ],
              ),
            ],
          ),
        ).animate().scale(
            begin: const Offset(0.8, 0.8),
            duration: 400.ms,
            curve: Curves.easeOutBack),
      ),
    );
  }

  Widget _overlayBtn(
      String label, Color bg, Color fg, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 4,
          shadowColor: bg.withOpacity(0.4),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Text(label,
            style: GoogleFonts.bangers(fontSize: 22, letterSpacing: 1.5)),
      ),
    );
  }

  Widget _overlayBtnSmall(
      String label, Color bg, Color fg, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        elevation: 0,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 13),
      ),
      child: Text(label,
          style: GoogleFonts.bangers(fontSize: 18, letterSpacing: 1)),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final String emoji;

  const _ScoreCard({
    required this.label,
    required this.value,
    required this.color,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: GoogleFonts.bangers(
                fontSize: 32,
                letterSpacing: 2,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.orbitron(
                fontSize: 10,
                color: AppTheme.textMid,
                fontWeight: FontWeight.w500,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}