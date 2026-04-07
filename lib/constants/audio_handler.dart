import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

class MyAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  AudioPlayer? _player;

  void setPlayer(AudioPlayer player) {
    _player = player;
  }

  @override
  Future<void> play() => _player?.play() ?? Future.value();

  @override
  Future<void> pause() => _player?.pause() ?? Future.value();

  @override
  Future<void> stop() => _player?.stop() ?? Future.value();

  @override
  Future<void> seek(Duration position) =>
      _player?.seek(position) ?? Future.value();

  @override
  Future<void> setSpeed(double speed) =>
      _player?.setSpeed(speed) ?? Future.value();

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) {
    LoopMode loopMode;
    if (repeatMode == AudioServiceRepeatMode.one) {
      loopMode = LoopMode.one;
    } else if (repeatMode == AudioServiceRepeatMode.all) {
      loopMode = LoopMode.all;
    } else {
      loopMode = LoopMode.off;
    }
    return _player?.setLoopMode(loopMode) ?? Future.value();
  }

  @override
  Future<void> skipToQueueItem(int index) =>
      _player?.seek(Duration.zero, index: index) ?? Future.value();
}
