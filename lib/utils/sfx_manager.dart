import 'package:audioplayers/audioplayers.dart';
import 'score_manager.dart';

/// Singleton SFX manager – plays short one-shot sound effects.
/// Respects the same SFX-enabled flag stored in SharedPreferences.
class SfxManager {
  SfxManager._();
  static final SfxManager instance = SfxManager._();

  final Map<String, AudioPlayer> _players = {};
  bool _enabled = true;
  bool _initialized = false;

  bool get isEnabled => _enabled;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    _enabled = await ScoreManager.getSfxEnabled();
  }

  Future<void> _play(String asset) async {
    if (!_enabled) return;
    // Reuse or create a player per sound key
    final key = asset;
    _players[key] ??= AudioPlayer();
    final p = _players[key]!;
    try {
      await p.stop();
      await p.setVolume(0.75);
      await p.play(AssetSource(asset));
    } catch (_) {}
  }

  Future<void> toggle() async {
    _enabled = !_enabled;
    await ScoreManager.setSfxEnabled(_enabled);
  }

  // ── Convenience methods ──────────────────────────────────────────────────
  Future<void> playPop()   => _play('sfx/pop.mp3');
  Future<void> playSwap()  => _play('sfx/swap.mp3');
  Future<void> playWin()   => _play('sfx/win.mp3');
  Future<void> playLose()  => _play('sfx/lose.mp3');
  Future<void> playPower() => _play('sfx/power.mp3');
  Future<void> playCombo() => _play('sfx/combo.mp3');

  void dispose() {
    for (final p in _players.values) {
      p.dispose();
    }
    _players.clear();
  }
}
