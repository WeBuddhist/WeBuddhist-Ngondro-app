import 'dart:async';

import 'package:flutter_pecha/core/utils/app_logger.dart';
import 'package:just_audio/just_audio.dart';

/// Quiet music that repeats and always fades in and out.
abstract class FourThoughtsMusic {
  /// Told when something else starts or stops the music: a call, another app,
  /// headphones pulled out, or a file that can't be played.
  set onChangedElsewhere(void Function(bool playing) listener);

  void setPlaying(bool playing);

  Future<void> dispose();
}

class FourThoughtsMusicPlayer implements FourThoughtsMusic {
  FourThoughtsMusicPlayer(this._asset);

  static const _fade = Duration(milliseconds: 900);
  static const _fadeStep = Duration(milliseconds: 45);

  final String _asset;
  final _logger = AppLogger('FourThoughtsMusic');

  AudioPlayer? _player;
  Future<void>? _loading;
  bool _loaded = false;

  /// Set while the phone's audio is let go of; the next start takes it back.
  Future<void>? _releasing;
  StreamSubscription<bool>? _playingSubscription;
  Timer? _fadeTimer;
  void Function(bool playing)? _onChangedElsewhere;
  double _volume = 0;
  bool _wanted = false;
  bool _disposed = false;

  @override
  set onChangedElsewhere(void Function(bool playing) listener) =>
      _onChangedElsewhere = listener;

  @override
  void setPlaying(bool playing) {
    if (_wanted == playing || _disposed) return;
    _wanted = playing;
    if (playing) {
      // A fade-out about to end must not stop what starts now.
      _fadeTimer?.cancel();
      unawaited(_start());
    } else {
      _fadeTo(0);
    }
  }

  Future<void> _start() async {
    try {
      await (_loading ??= _load());
      final releasing = _releasing;
      if (_wanted && releasing != null) {
        await releasing;
        // Another start may have taken it back meanwhile.
        if (_wanted && !_disposed && _releasing == releasing) {
          _releasing = null;
          await _player!.load();
        }
      }
      if (_disposed) return;
      // Turned off while loading.
      if (!_wanted) return _release();
      // Not awaited: with a loop it completes only when the music stops.
      unawaited(_player!.play().catchError(_onError));
      _fadeTo(1);
    } catch (e) {
      _onError(e);
    }
  }

  void _onError(Object error) {
    _logger.warning('Failed to play the music: $error');
    // So the next try loads it again.
    _loading = null;
    _loaded = false;
    _releasing = null;
    if (!_wanted || _disposed) return;
    _wanted = false;
    _onChangedElsewhere?.call(false);
  }

  Future<void> _load() async {
    await _playingSubscription?.cancel();
    await _player?.dispose();
    final player = _player = AudioPlayer();
    await player.setAsset(_asset);
    await player.setLoopMode(LoopMode.one);
    await player.setVolume(_volume = 0);
    if (_disposed) {
      await player.dispose();
      return;
    }
    _loaded = true;
    // The first value is only where it stands now.
    _playingSubscription = player.playingStream.skip(1).listen((playing) {
      if (playing == _wanted) return;
      // Still fading out is not a change.
      if (playing && _fadeTimer != null) return;
      _wanted = playing;
      _onChangedElsewhere?.call(playing);
    });
  }

  void _fadeTo(double target) {
    _fadeTimer?.cancel();
    final step = _fadeStep.inMilliseconds / _fade.inMilliseconds;
    _fadeTimer = Timer.periodic(_fadeStep, (timer) {
      _volume =
          target > _volume
              ? (_volume + step).clamp(0, target).toDouble()
              : (_volume - step).clamp(target, 1).toDouble();
      unawaited(_player?.setVolume(_volume));
      if (_volume != target) return;
      timer.cancel();
      _fadeTimer = null;
      if (target == 0) _release();
    });
  }

  /// Not just a pause: that would keep the phone's audio open while silent.
  /// The place in the music is kept.
  void _release() {
    if (!_loaded || _releasing != null) return;
    _releasing = _player!.stop();
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    _fadeTimer?.cancel();
    await _playingSubscription?.cancel();
    await _player?.dispose();
  }
}
