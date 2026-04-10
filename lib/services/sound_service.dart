import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final Map<String, AudioPlayer> _players = {};
  bool enabled = true;

  Future<void> init() async {
    // Pre-create players for each sound
    for (final name in [
      'tap',
      'tick',
      'correct',
      'success',
      'fail',
      'levelup',
      'warning',
    ]) {
      _players[name] = AudioPlayer();
    }
  }

  Future<void> play(String name) async {
    if (!enabled) return;
    try {
      final player = _players[name];
      if (player != null) {
        await player.stop();
        await player.play(AssetSource('sounds/$name.mp3'));
      }
    } catch (_) {
      // Sound files may not exist — silently ignore
    }
  }

  void dispose() {
    for (final player in _players.values) {
      player.dispose();
    }
    _players.clear();
  }
}
