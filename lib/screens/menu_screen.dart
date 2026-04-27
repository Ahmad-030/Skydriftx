import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../utils/app_theme.dart';
import '../utils/music_manager.dart';
import '../utils/sfx_manager.dart';
import '../utils/score_manager.dart';
import 'game_screen.dart';
import 'highscore_screen.dart';
import 'about_screen.dart';
import 'privacy_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  bool _musicEnabled = true;
  DateTime? _lastBackPress;
  late AnimationController _floatController;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    _syncMusicState();
    // Resume music when returning to menu (e.g. after game)
    MusicManager.instance.resume();
  }

  void _syncMusicState() {
    setState(() => _musicEnabled = MusicManager.instance.isEnabled);
  }

  Future<void> _toggleMusic() async {
    await MusicManager.instance.toggle();
    setState(() => _musicEnabled = MusicManager.instance.isEnabled);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  void _onBackPressed() {
    final now = DateTime.now();
    final isDoubleTap = _lastBackPress != null &&
        now.difference(_lastBackPress!) < const Duration(seconds: 2);

    if (isDoubleTap) {
      SystemNavigator.pop();
    } else {
      _lastBackPress = now;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Text('🚪', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 10),
              Text(
                'Press back again to exit',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          backgroundColor: AppTheme.primaryDark,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onBackPressed();
      },
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/bg_menu.png'),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE3F2FD).withOpacity(0.78),
                  Color(0xFFBBDEFB).withOpacity(0.70),
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 32),

                  // ── Lottie bird + title (floating) ───────────────────────
                  AnimatedBuilder(
                    animation: _floatAnim,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, _floatAnim.value),
                      child: child,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withOpacity(0.25),
                                blurRadius: 24,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: Lottie.asset(
                              'assets/bird.json',
                              fit: BoxFit.contain,
                              repeat: true,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'SkyDriftX',
                          style: GoogleFonts.bangers(
                            fontSize: 50,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.primaryDark,
                            letterSpacing: 4,
                          ),
                        ),
                        Text(
                          'Tap. Drift. Survive.',
                          style: GoogleFonts.orbitron(
                            fontSize: 12,
                            color: AppTheme.textMid,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.3),
                  // ─────────────────────────────────────────────────────────

                  const SizedBox(height: 40),

                  // Buttons
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 36),
                      child: Column(
                        children: [
                          _MenuButton(
                            label: 'Play',
                            icon: '▶️',
                            isPrimary: true,
                            delay: 100,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const GameScreen()),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _MenuButton(
                            label: 'High Score',
                            icon: '🏆',
                            delay: 200,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const HighScoreScreen()),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _MenuButton(
                            label: 'About',
                            icon: 'ℹ️',
                            delay: 300,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const AboutScreen()),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _MenuButton(
                            label: 'Privacy Policy',
                            icon: '🔒',
                            delay: 400,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const PrivacyScreen()),
                            ),
                          ),
                          const Spacer(),

                          // ── Bottom row: Music toggle + Exit ─────────────
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _IconToggle(
                                icon: _musicEnabled ? '🎵' : '🔇',
                                label: _musicEnabled ? 'Music On' : 'Music Off',
                                onTap: _toggleMusic,
                                active: _musicEnabled,
                              ),
                              const SizedBox(width: 12),
                              _IconToggle(
                                icon: '🚪',
                                label: 'Exit',
                                onTap: _onBackPressed,
                              ),
                            ],
                          ).animate().fadeIn(delay: 500.ms, duration: 500.ms),
                          // ─────────────────────────────────────────────────

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final String icon;
  final bool isPrimary;
  final int delay;
  final VoidCallback onTap;

  const _MenuButton({
    required this.label,
    required this.icon,
    required this.delay,
    required this.onTap,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isPrimary ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: (isPrimary
                  ? AppTheme.primary
                  : AppTheme.primary.withOpacity(0.15)),
              blurRadius: isPrimary ? 20 : 8,
              offset: const Offset(0, 4),
            ),
          ],
          border: isPrimary
              ? null
              : Border.all(color: AppTheme.border, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.bangers(
                fontSize: 22,
                fontWeight: FontWeight.w400,
                color: isPrimary ? Colors.white : AppTheme.textDark,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay), duration: 400.ms)
        .slideX(begin: -0.15, duration: 400.ms, curve: Curves.easeOutCubic);
  }
}

class _IconToggle extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const _IconToggle({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: active ? Colors.white : AppTheme.border.withOpacity(0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? AppTheme.border : AppTheme.textLight,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: active ? AppTheme.textMid : AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}