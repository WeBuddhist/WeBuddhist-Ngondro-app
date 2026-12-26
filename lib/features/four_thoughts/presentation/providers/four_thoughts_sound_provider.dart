import 'package:flutter/widgets.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/services/four_thoughts_music.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The brand's music file; empty when it has none.
final fourThoughtsAudioProvider = Provider<String>(
  (ref) => Brand.fourThoughtsAudio,
);

final fourThoughtsMusicProvider = Provider<FourThoughtsMusic>((ref) {
  final music = FourThoughtsMusicPlayer(ref.watch(fourThoughtsAudioProvider));
  ref.onDispose(music.dispose);
  return music;
});

/// Lives as long as the app, so the sound buttons keep their state until the
/// app is closed. Nothing is stored.
final fourThoughtsSoundProvider =
    StateNotifierProvider<FourThoughtsSound, FourThoughtsSoundState>(
      (ref) => FourThoughtsSound(
        // Without a file nothing may play, whatever the buttons say.
        ref.watch(fourThoughtsAudioProvider).isEmpty
            ? null
            : ref.watch(fourThoughtsMusicProvider),
      ),
    );

/// Whether each place has its sound on. Home starts silent; opening the screen
/// starts the music.
@immutable
class FourThoughtsSoundState {
  const FourThoughtsSoundState({this.home = false, this.screen = true});

  final bool home;
  final bool screen;
}

/// Plays the music while a place with its sound on is in view: the card on
/// Home, or the screen over it.
class FourThoughtsSound extends StateNotifier<FourThoughtsSoundState>
    with WidgetsBindingObserver {
  FourThoughtsSound(this._music) : super(const FourThoughtsSoundState()) {
    _music?.onChangedElsewhere = _onChangedElsewhere;
    WidgetsBinding.instance.addObserver(this);
  }

  final FourThoughtsMusic? _music;
  bool _homeVisible = false;
  bool _screenOpen = false;
  bool _inForeground = true;

  /// The card came into view, or left it: another tab, or a screen on top.
  void setHomeVisible(bool visible) {
    _homeVisible = visible;
    _update();
  }

  void setScreenOpen(bool open) {
    _screenOpen = open;
    _update();
  }

  /// Sound turned on at Home goes on into the screen.
  void toggleHome() =>
      _set(home: !state.home, screen: state.home ? state.screen : true);

  /// Sound turned off in the screen stays off back at Home, and the next time
  /// the screen opens.
  void toggleScreen() =>
      _set(home: state.screen ? false : state.home, screen: !state.screen);

  void _set({required bool home, required bool screen}) {
    state = FourThoughtsSoundState(home: home, screen: screen);
    _update();
  }

  void _update() => _music?.setPlaying(
    _inForeground && (_screenOpen ? state.screen : _homeVisible && state.home),
  );

  /// Keeps the button in view true to what is heard.
  void _onChangedElsewhere(bool playing) {
    if (!mounted) return;
    if (_screenOpen) {
      _set(home: state.home, screen: playing);
    } else if (_homeVisible) {
      _set(home: playing, screen: state.screen);
    } else {
      _update();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Inactive is only a shade or a dialog over the app.
    if (state == AppLifecycleState.inactive) return;
    _inForeground = state == AppLifecycleState.resumed;
    _update();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
