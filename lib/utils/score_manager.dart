import 'package:shared_preferences/shared_preferences.dart';

class ScoreManager {
  static const String _highScoreKey = 'high_score';
  static const String _scoreHistoryKey = 'score_history';
  static const String _soundKey = 'sound_enabled';
  static const String _musicKey = 'music_enabled';
  static const String _sfxKey = 'sfx_enabled';

  static Future<int> getHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_highScoreKey) ?? 0;
  }

  static Future<bool> submitScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_highScoreKey) ?? 0;
    bool isNew = false;
    if (score > current) {
      await prefs.setInt(_highScoreKey, score);
      isNew = true;
    }
    final raw = prefs.getStringList(_scoreHistoryKey) ?? [];
    final history = raw.map(int.parse).toList();
    history.insert(0, score);
    if (history.length > 10) history.removeLast();
    await prefs.setStringList(
        _scoreHistoryKey, history.map((e) => e.toString()).toList());
    return isNew;
  }

  static Future<List<int>> getScoreHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_scoreHistoryKey) ?? [];
    return raw.map(int.parse).toList();
  }

  static Future<bool> getSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_soundKey) ?? true;
  }

  static Future<void> setSoundEnabled(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, val);
  }

  // ── Music ──────────────────────────────────────────────────────────────────
  static Future<bool> getMusicEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_musicKey) ?? true;
  }

  static Future<void> setMusicEnabled(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicKey, val);
  }
  // ──────────────────────────────────────────────────────────────────────────

  // ── SFX ───────────────────────────────────────────────────────────────────
  static Future<bool> getSfxEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sfxKey) ?? true;
  }

  static Future<void> setSfxEnabled(bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sfxKey, val);
  }
  // ──────────────────────────────────────────────────────────────────────────

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_highScoreKey);
    await prefs.remove(_scoreHistoryKey);
  }
}
