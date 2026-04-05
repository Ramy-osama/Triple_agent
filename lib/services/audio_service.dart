import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _bgPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isMuted = false;
  double _volume = 0.5;

  bool get isPlaying => _isPlaying;
  bool get isMuted => _isMuted;
  double get volume => _volume;

  Future<void> playBackgroundMusic() async {
    if (_isPlaying) return;
    try {
      await _bgPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgPlayer.setVolume(_isMuted ? 0.0 : _volume);
      await _bgPlayer.play(AssetSource('audio/background_music.mp3'));
      _isPlaying = true;
    } catch (_) {
      // Audio file may not exist yet
    }
  }

  Future<void> stopBackgroundMusic() async {
    await _bgPlayer.stop();
    _isPlaying = false;
  }

  Future<void> setVolume(double vol) async {
    _volume = vol.clamp(0.0, 1.0);
    if (!_isMuted) {
      await _bgPlayer.setVolume(_volume);
    }
  }

  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    await _bgPlayer.setVolume(_isMuted ? 0.0 : _volume);
  }

  Future<void> setMuted(bool muted) async {
    _isMuted = muted;
    await _bgPlayer.setVolume(_isMuted ? 0.0 : _volume);
  }

  void dispose() {
    _bgPlayer.dispose();
  }
}
