import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import '../utils/app_theme.dart';
import '../utils/music_manager.dart';
import '../utils/sfx_manager.dart';
import 'menu_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Init music + SFX early so they're ready before menu
    MusicManager.instance.init();
    SfxManager.instance.init();

    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const MenuScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg_splash.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFE3F2FD).withOpacity(0.72),
                Color(0xFFBBDEFB).withOpacity(0.60),
                Color(0xFF90CAF9).withOpacity(0.55),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),

                // ── Lottie bird ──────────────────────────────────────────────
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(36),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.25),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: Lottie.asset(
                      'assets/bird.json',
                      fit: BoxFit.contain,
                      repeat: true,
                    ),
                  ),
                )
                    .animate()
                    .scale(
                  begin: const Offset(0.3, 0.3),
                  duration: 700.ms,
                  curve: Curves.elasticOut,
                )
                    .fadeIn(duration: 400.ms),
                // ─────────────────────────────────────────────────────────────

                const SizedBox(height: 28),

                Text(
                  'SkyDriftX',
                  style: GoogleFonts.bangers(
                    fontSize: 58,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.primaryDark,
                    letterSpacing: 4,
                  ),
                )
                    .animate()
                    .slideY(begin: 0.5, duration: 600.ms, curve: Curves.easeOutCubic)
                    .fadeIn(delay: 300.ms, duration: 500.ms),

                const SizedBox(height: 10),

                Text(
                  'Tap. Drift. Survive.',
                  style: GoogleFonts.orbitron(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textMid,
                    letterSpacing: 2.5,
                  ),
                ).animate().fadeIn(delay: 700.ms, duration: 500.ms),

                const Spacer(flex: 2),

                Column(
                  children: [
                    SizedBox(
                      width: 180,
                      child: LinearProgressIndicator(
                        backgroundColor: Colors.white.withOpacity(0.5),
                        valueColor:
                        const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                        borderRadius: BorderRadius.circular(10),
                        minHeight: 5,
                      ),
                    ).animate().fadeIn(delay: 800.ms, duration: 400.ms),
                    const SizedBox(height: 10),
                    Text(
                      'Loading...',
                      style: GoogleFonts.orbitron(
                        fontSize: 11,
                        color: AppTheme.textLight,
                        letterSpacing: 1.5,
                      ),
                    ).animate().fadeIn(delay: 900.ms, duration: 400.ms),
                  ],
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}