import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/services/four_thoughts_music.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs the real player against a stand-in for the phone's side of just_audio.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  const methods = 'com.ryanheise.just_audio.methods';
  const fade = Duration(milliseconds: 1300);

  late Set<String> open;
  late List<String> calls;
  late FourThoughtsMusicPlayer music;

  setUp(() {
    open = {};
    calls = [];
    // The player copies the file out of the app before it plays it.
    final folder = Directory.systemTemp.createTempSync('four_thoughts_music');
    addTearDown(() => folder.deleteSync(recursive: true));
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => folder.path,
    );
    messenger.setMockMessageHandler(
      'flutter/assets',
      (message) async => ByteData(8),
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('com.ryanheise.audio_session'),
      (call) async => null,
    );
    messenger.setMockMethodCallHandler(const MethodChannel(methods), (
      call,
    ) async {
      final id = (call.arguments as Map?)?['id'] as String?;
      if (call.method == 'init') {
        open.add(id!);
        late MockStreamHandlerEventSink events;
        messenger.setMockStreamHandler(
          EventChannel('com.ryanheise.just_audio.events.$id'),
          MockStreamHandler.inline(onListen: (_, sink) => events = sink),
        );
        messenger.setMockStreamHandler(
          EventChannel('com.ryanheise.just_audio.data.$id'),
          MockStreamHandler.inline(onListen: (_, __) {}),
        );
        messenger.setMockMethodCallHandler(MethodChannel('$methods.$id'), (
          call,
        ) async {
          calls.add(call.method);
          if (call.method != 'load') return {};
          events.success({
            'processingState': 3, // Ready.
            'updateTime': DateTime.now().millisecondsSinceEpoch,
            'updatePosition': 0,
            'bufferedPosition': 0,
            'duration': 130000000,
            'currentIndex': 0,
          });
          return {'duration': 130000000};
        });
      } else if (call.method == 'disposePlayer') {
        open.remove(id);
      }
      return {};
    });
    music = FourThoughtsMusicPlayer('music.m4a');
  });

  Future<void> wait([Duration time = fade]) => Future<void>.delayed(time);

  test('lets go of the audio when off, and takes it back when on', () async {
    music.setPlaying(true);
    await wait();
    expect(open, hasLength(1));
    expect(calls, contains('play'));

    music.setPlaying(false);
    await wait();
    expect(open, isEmpty);

    calls.clear();
    music.setPlaying(true);
    await wait();
    expect(open, hasLength(1));
    expect(calls, contains('play'));
    await music.dispose();
    expect(open, isEmpty);
  });

  test('ends as last asked after quick taps', () async {
    var changedElsewhere = false;
    music.onChangedElsewhere = (_) => changedElsewhere = true;
    for (var i = 0; i < 7; i++) {
      music.setPlaying(i.isEven);
      await wait(Duration(milliseconds: 20 + 170 * i));
    }
    await wait();
    expect(open, hasLength(1));
    music.setPlaying(false);
    await wait();
    expect(open, isEmpty);
    // Off again before the file has loaded.
    music
      ..setPlaying(true)
      ..setPlaying(false);
    await wait();
    expect(open, isEmpty);
    expect(changedElsewhere, isFalse);
    await music.dispose();
  });
}
