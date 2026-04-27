import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_theme.dart';
import '../utils/score_manager.dart';

class HighScoreScreen extends StatefulWidget {
  const HighScoreScreen({super.key});

  @override
  State<HighScoreScreen> createState() => _HighScoreScreenState();
}

class _HighScoreScreenState extends State<HighScoreScreen> {
  int _highScore = 0;
  List<int> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final high = await ScoreManager.getHighScore();
    final hist = await ScoreManager.getScoreHistory();
    if (mounted) {
      setState(() {
        _highScore = high;
        _history = hist;
        _loading = false;
      });
    }
  }

  Future<void> _clearScores() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Clear Scores?', style: GoogleFonts.fredoka(fontSize: 22, color: AppTheme.textDark)),
        content: Text('This will erase all your scores.', style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.poppins(color: AppTheme.textMid)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            child: Text('Clear', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ScoreManager.clearAll();
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg_highscore.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFE3F2FD).withOpacity(0.82),
                Color(0xFFBBDEFB).withOpacity(0.75),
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
                        'High Scores',
                        style: GoogleFonts.bangers(
                          fontSize: 32,
                          letterSpacing: 2,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _clearScores,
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
                          child: const Icon(Icons.delete_outline_rounded,
                              color: AppTheme.danger),
                        ),
                      ),
                    ],
                  ),
                ),

                if (_loading)
                  const Expanded(child: Center(child: CircularProgressIndicator()))
                else
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          // Top score highlight
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFB300), Color(0xFFFF6F00)],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.gold.withOpacity(0.4),
                                  blurRadius: 20,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                const Text('🏆', style: TextStyle(fontSize: 52)),
                                const SizedBox(height: 8),
                                Text(
                                  '$_highScore',
                                  style: GoogleFonts.fredoka(
                                    fontSize: 64,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Personal Best',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          )
                              .animate()
                              .scale(begin: const Offset(0.85, 0.85), duration: 600.ms, curve: Curves.elasticOut)
                              .fadeIn(duration: 400.ms),

                          const SizedBox(height: 24),

                          if (_history.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                children: [
                                  const Text('🎮', style: TextStyle(fontSize: 40)),
                                  const SizedBox(height: 12),
                                  Text(
                                    'No games played yet!\nGet flying!',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      color: AppTheme.textMid,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Recent Scores',
                                style: GoogleFonts.fredoka(
                                  fontSize: 20,
                                  color: AppTheme.textDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...List.generate(_history.length, (i) {
                              final s = _history[i];
                              final isTop = i == 0;
                              return _ScoreRow(
                                rank: i + 1,
                                score: s,
                                isTop: isTop,
                                delay: i * 60,
                              );
                            }),
                          ],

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

class _ScoreRow extends StatelessWidget {
  final int rank;
  final int score;
  final bool isTop;
  final int delay;

  const _ScoreRow({
    required this.rank,
    required this.score,
    required this.isTop,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final rankEmoji = rank == 1 ? '🥇' : rank == 2 ? '🥈' : rank == 3 ? '🥉' : '#$rank';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: isTop ? AppTheme.gold.withOpacity(0.08) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTop ? AppTheme.gold.withOpacity(0.4) : AppTheme.border,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.05),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            rankEmoji,
            style: TextStyle(
              fontSize: rank <= 3 ? 24 : 16,
              color: AppTheme.textMid,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Score',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppTheme.textMid,
            ),
          ),
          const Spacer(),
          Text(
            '$score',
            style: GoogleFonts.fredoka(
              fontSize: 24,
              color: isTop ? AppTheme.gold : AppTheme.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay), duration: 350.ms)
        .slideX(begin: 0.15, duration: 350.ms, curve: Curves.easeOutCubic);
  }
}