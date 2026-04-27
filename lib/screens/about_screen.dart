import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg_about.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFE3F2FD).withOpacity(0.80),
                Color(0xFFBBDEFB).withOpacity(0.72),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // App bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withOpacity(0.1),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.arrow_back_rounded,
                              color: AppTheme.primaryDark),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'About',
                        style: GoogleFonts.bangers(
                          fontSize: 32,
                          letterSpacing: 2,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // App logo card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withOpacity(0.12),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
                                  ),
                                  borderRadius: BorderRadius.circular(22),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primary.withOpacity(0.3),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text('🐦', style: TextStyle(fontSize: 44)),
                                ),
                              )
                                  .animate()
                                  .scale(begin: const Offset(0.5, 0.5), duration: 600.ms, curve: Curves.elasticOut),
                              const SizedBox(height: 16),
                              Text(
                                'SkyDriftX',
                                style: GoogleFonts.bangers(
                                  fontSize: 40,
                                  letterSpacing: 2,
                                  color: AppTheme.primaryDark,

                                ),
                              ),

                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppTheme.sky,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Tap. Drift. Survive.',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.primary,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2),

                        const SizedBox(height: 16),

                        // Description
                        _InfoCard(
                          title: 'About the Game',
                          icon: '🎮',
                          content:
                          'SkyDriftX is a fast-paced arcade game where you control a drifting bird through an endless sky. Tap to fly, time your moves, and survive as long as possible while obstacles get harder!\n\nChallenge yourself with perfect passes, combo streaks, and compete for the ultimate high score.',
                          delay: 100,
                        ),

                        const SizedBox(height: 12),

                        // Developer
                        _InfoCard(
                          title: 'Developer',
                          icon: '👨‍💻',
                          content:
                          'Developed by Maria Cabisca\nMaria Cabisca Apps\n\n📧 marialcabisca@gmail.com',
                          delay: 200,
                        ),


                        const SizedBox(height: 12),

                        // How to play
                        _InfoCard(
                          title: 'How to Play',
                          icon: '📖',
                          content:
                          '👆 Tap the screen to make the bird fly up\n⬇️ Release to let gravity pull it down\n🧱 Navigate through the pipes\n✨ Pass through the center for bonus points\n🔥 Build combos for streak bonuses\n⚡ Speed increases over time — how long can you last?',
                          delay: 400,
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String icon;
  final String content;
  final int delay;

  const _InfoCard({
    required this.title,
    required this.icon,
    required this.content,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.fredoka(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: AppTheme.textMid,
              height: 1.7,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay), duration: 400.ms)
        .slideY(begin: 0.15, duration: 400.ms, curve: Curves.easeOutCubic);
  }
}