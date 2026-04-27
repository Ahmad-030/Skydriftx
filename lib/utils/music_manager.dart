import 'package:audioplayers/audioplayers.dart';
import 'score_manager.dart';

/// Singleton that owns the background music player.
/// Call [init] once (e.g. in MenuScreen.initState), then use
/// [play], [pause], [toggle], and [isEnabled] anywhere.
class MusicManager {
  MusicManager._();
  static final MusicManager instance = MusicManager._();

  final AudioPlayer _player = AudioPlayer();
  bool _enabled = true;
  bool _initialized = false;

  bool get isEnabled => _enabled;

  /// Load saved preference and start looping music if enabled.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    _enabled = await ScoreManager.getMusicEnabled();
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(0.45);
    if (_enabled) {
      await _player.play(AssetSource('music.mp3'));
    }
  }

  Future<void> play() async {
    if (!_enabled) return;
    final state = _player.state;
    if (state != PlayerState.playing) {
      await _player.play(AssetSource('music.mp3'));
    }
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    if (_enabled) await _player.resume();
  }

  /// Toggle music on/off, persist to SharedPreferences.
  Future<void> toggle() async {
    _enabled = !_enabled;
    await ScoreManager.setMusicEnabled(_enabled);
    if (_enabled) {
      await _player.play(AssetSource('music.mp3'));
    } else {
      await _player.pause();
    }
  }

  void dispose() {
    _player.dispose();
  }
}