import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_sound_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/screens/four_thoughts_screen.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/services/four_thoughts_music.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_card.dart';
import 'package:flutter_pecha/features/mala/presentation/widgets/mantra_marquee.dart';
import 'package:flutter_pecha/shared/utils/helper_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// A thought shown on 24 December 2026, whichever it is.
final _day = DateTime(2026, 12, 24, 9);

class _FakeMusic implements FourThoughtsMusic {
  bool playing = false;
  late void Function(bool playing) changeElsewhere;

  @override
  set onChangedElsewhere(void Function(bool playing) listener) =>
      changeElsewhere = listener;

  @override
  void setPlaying(bool playing) => this.playing = playing;

  @override
  Future<void> dispose() async {}
}

void main() {
  late _FakeMusic music;
  setUp(() => music = _FakeMusic());

  Future<void> pumpHome(
    WidgetTester tester, {
    String location = '/home',
    String imageAsset = 'missing.jpg',
    String audioAsset = 'music.m4a',
    double textScale = 1,
    bool reduceMotion = false,
    Size size = const Size(390, 844),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/home',
          builder:
              (_, __) => Scaffold(
                body: SingleChildScrollView(
                  child: FourThoughtsCard(
                    height: size.height * 0.6,
                    now: _day,
                    imageAsset: imageAsset,
                  ),
                ),
              ),
        ),
        GoRoute(path: '/other', builder: (_, __) => const SizedBox()),
        GoRoute(
          path: '/thoughts',
          name: 'home-four-thoughts',
          builder:
              (_, state) => FourThoughtsScreen(
                initialThought: int.parse(
                  state.uri.queryParameters['thought']!,
                ),
                imageAsset: imageAsset,
              ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          fourThoughtsAudioProvider.overrideWithValue(audioAsset),
          fourThoughtsMusicProvider.overrideWithValue(music),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder:
              (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(textScale),
                  disableAnimations: reduceMotion,
                ),
                child: child!,
              ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('fourThoughtOfDay', () {
    test('is the same all day and moves on at midnight', () {
      final morning = fourThoughtOfDay(DateTime(2026, 12, 24));
      expect(fourThoughtOfDay(DateTime(2026, 12, 24, 23, 59)), morning);
      expect(fourThoughtOfDay(DateTime(2026, 12, 25)), (morning + 1) % 4);
    });

    test('shows all four in four days', () {
      expect({
        for (var i = 0; i < 4; i++)
          fourThoughtOfDay(DateTime(2026, 12, 30 + i)),
      }, hasLength(4));
    });
  });

  Finder heading(FourThought thought) =>
      find.text(withTibetanLineBreakOpportunities(thought.heading));

  final today = fourThoughtOfDay(_day);
  FourThought after(int days) => fourThoughts[(today + days) % 4];

  Future<void> swipe(WidgetTester tester, {bool back = false}) async {
    await tester.fling(
      find.byType(PageView),
      Offset(back ? 300 : -300, 0),
      800,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a tap opens the screen on the thought shown', (tester) async {
    await pumpHome(tester);
    expect(heading(after(0)), findsOneWidget);
    await swipe(tester);
    expect(heading(after(1)), findsOneWidget);

    // On the image, away from the words.
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    expect(find.byType(FourThoughtsScreen), findsOneWidget);
    expect(heading(after(1)), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(FourThoughtsScreen), findsNothing);
    expect(heading(after(1)), findsOneWidget);
  });

  testWidgets('the card moves on every 10 seconds and goes round', (
    tester,
  ) async {
    await pumpHome(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(heading(after(0)), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(heading(after(1)), findsOneWidget);

    for (var i = 2; i <= 4; i++) {
      await tester.pump(fourThoughtsInterval);
      await tester.pumpAndSettle();
      expect(heading(after(i)), findsOneWidget);
    }
  });

  testWidgets('a swipe starts the 10 seconds again', (tester) async {
    await pumpHome(tester);
    await tester.pump(const Duration(seconds: 8));
    await swipe(tester);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(heading(after(1)), findsOneWidget);
  });

  testWidgets('the card waits while the screen covers it', (tester) async {
    await pumpHome(tester);
    await tester.tapAt(const Offset(200, 60));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    // The screen itself never moves by itself.
    expect(heading(after(0)), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(heading(after(0)), findsOneWidget);
    await tester.pump(fourThoughtsInterval);
    await tester.pumpAndSettle();
    expect(heading(after(1)), findsOneWidget);
  });

  testWidgets('with animations off, the card moves only by swipe', (
    tester,
  ) async {
    await pumpHome(tester, reduceMotion: true);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(heading(after(0)), findsOneWidget);
    await swipe(tester);
    expect(heading(after(1)), findsOneWidget);
  });

  testWidgets('a tap on the Tibetan shows the English, another hides it', (
    tester,
  ) async {
    await pumpHome(tester, location: '/thoughts?thought=0');
    final verse = find.text(
      withTibetanLineBreakOpportunities(fourThoughts[0].verse.join('\n')),
    );
    expect(find.text(fourThoughts[0].meaning), findsNothing);
    await tester.tap(verse);
    await tester.pumpAndSettle();
    expect(verse, findsOneWidget);
    expect(find.text(fourThoughts[0].meaning), findsOneWidget);
    // The next thought keeps it.
    await swipe(tester);
    expect(find.text(fourThoughts[1].meaning), findsOneWidget);
    await tester.tap(heading(fourThoughts[1]));
    await tester.pumpAndSettle();
    expect(find.text(fourThoughts[1].meaning), findsNothing);
  });

  testWidgets('the screen goes round both ways by swipe', (tester) async {
    await pumpHome(tester, location: '/thoughts?thought=0');
    await swipe(tester, back: true);
    expect(heading(fourThoughts.last), findsOneWidget);
    for (final thought in fourThoughts) {
      await swipe(tester);
      expect(heading(thought), findsOneWidget);
    }
  });

  testWidgets('shows the image alone, then the same thought again', (
    tester,
  ) async {
    await pumpHome(tester, location: '/thoughts?thought=0');
    await swipe(tester);
    expect(find.byType(MantraMarquee), findsNothing);
    await tester.tap(find.byTooltip('Show thangka'));
    // Not pumpAndSettle: the verse never stops moving.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(heading(fourThoughts[1]).hitTestable(), findsNothing);
    // Only the verse of the thought they were on.
    expect(
      tester.widget<MantraMarquee>(find.byType(MantraMarquee)).text,
      fourThoughts[1].verse.join(' '),
    );
    expect(find.byTooltip('Show thangka'), findsNothing);

    await tester.tap(find.byTooltip('Show verse'));
    await tester.pumpAndSettle();
    expect(find.byType(MantraMarquee), findsNothing);
    expect(heading(fourThoughts[1]).hitTestable(), findsOneWidget);
  });

  group('zoom', () {
    const asset = 'brand/ngondro/assets/thangka.jpg';

    Future<void> openImage(
      WidgetTester tester, {
      Size size = const Size(390, 844),
    }) async {
      // Before the screen: its fonts would try the network in real time.
      await tester.pumpWidget(const SizedBox());
      final context = tester.element(find.byType(SizedBox));
      await tester.runAsync(() async {
        for (final sharpness in [1, 3]) {
          await precacheImage(
            ResizeImage(
              const AssetImage(asset),
              width: size.width.toInt() * sharpness,
              policy: ResizeImagePolicy.fit,
            ),
            context,
          );
        }
      });
      await pumpHome(
        tester,
        location: '/thoughts?thought=0',
        imageAsset: asset,
        size: size,
      );
      await tester.tap(find.byTooltip('Show thangka'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    double zoom(WidgetTester tester) =>
        tester
            .widget<InteractiveViewer>(find.byType(InteractiveViewer))
            .transformationController!
            .value
            .getMaxScaleOnAxis();

    Future<void> doubleTap(WidgetTester tester, Offset at) async {
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tapAt(at);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    for (final size in [const Size(390, 844), const Size(360, 640)]) {
      testWidgets('a pinch stays in the frame, clear of the verse, at $size', (
        tester,
      ) async {
        await openImage(tester, size: size);
        final viewer = find.byType(InteractiveViewer);
        final frame = tester.getRect(viewer);
        // The frame is the image itself, not the space around it.
        expect(frame.height / frame.width, closeTo(3200 / 2060, 0.01));
        final verse = tester.getRect(find.byType(MantraMarquee));
        expect(frame.bottom, lessThan(verse.top));
        expect(
          tester.getRect(find.byTooltip('Close')).bottom,
          lessThanOrEqualTo(frame.top),
        );

        final one = await tester.startGesture(
          frame.center - const Offset(20, 0),
        );
        final two = await tester.startGesture(
          frame.center + const Offset(20, 0),
        );
        for (var i = 0; i < 10; i++) {
          await one.moveBy(const Offset(-10, 0));
          await two.moveBy(const Offset(10, 0));
          await tester.pump();
        }
        await one.up();
        await two.up();
        // Past the wait for a second tap.
        await tester.pump(const Duration(milliseconds: 400));
        expect(zoom(tester), closeTo(3, 0.01));
        expect(tester.getRect(viewer), frame);
        expect(
          tester.widget<InteractiveViewer>(viewer).clipBehavior,
          Clip.hardEdge,
        );
        expect(tester.getRect(find.byType(MantraMarquee)), verse);
      });
    }

    testWidgets('a double tap zooms in, and out again', (tester) async {
      await openImage(tester);
      final spot = tester.getRect(find.byType(InteractiveViewer)).center;
      await doubleTap(tester, spot + const Offset(60, -80));
      expect(zoom(tester), closeTo(3, 0.01));
      await doubleTap(tester, spot);
      expect(zoom(tester), closeTo(1, 0.01));
    });
  });

  testWidgets('with animations off, the image has no moving verse', (
    tester,
  ) async {
    await pumpHome(tester, location: '/thoughts?thought=0', reduceMotion: true);
    await tester.tap(find.byTooltip('Show thangka'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Show verse'), findsOneWidget);
    expect(find.byType(MantraMarquee), findsNothing);
  });

  group('music', () {
    Future<void> tapSound(WidgetTester tester, {required bool on}) async {
      await tester.tap(find.byTooltip(on ? 'Turn sound on' : 'Turn sound off'));
      await tester.pumpAndSettle();
    }

    Future<void> openScreen(WidgetTester tester) async {
      await tester.tapAt(const Offset(200, 60));
      await tester.pumpAndSettle();
      expect(find.byType(FourThoughtsScreen), findsOneWidget);
    }

    Future<void> close(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(FourThoughtsScreen), findsNothing);
    }

    testWidgets('is off on Home until its button is tapped', (tester) async {
      await pumpHome(tester);
      expect(music.playing, isFalse);
      await tapSound(tester, on: true);
      expect(music.playing, isTrue);
      // The button doesn't open the screen under it.
      expect(find.byType(FourThoughtsScreen), findsNothing);
      await tapSound(tester, on: false);
      expect(music.playing, isFalse);
    });

    testWidgets('its button looks small but is easy to tap', (tester) async {
      await pumpHome(tester);
      final button = find.byTooltip('Turn sound on');
      expect(tester.getSize(find.byType(IconButton)), const Size.square(48));
      await tester.tapAt(tester.getCenter(button) + const Offset(22, 0));
      await tester.pumpAndSettle();
      expect(music.playing, isTrue);
    });

    testWidgets('plays while the screen is open, then stops at Home', (
      tester,
    ) async {
      await pumpHome(tester);
      await openScreen(tester);
      expect(music.playing, isTrue);
      await close(tester);
      expect(music.playing, isFalse);
      expect(find.byTooltip('Turn sound on'), findsOneWidget);
    });

    testWidgets('turned on at Home, goes on through the screen and back', (
      tester,
    ) async {
      await pumpHome(tester);
      await tapSound(tester, on: true);
      await openScreen(tester);
      expect(music.playing, isTrue);
      await close(tester);
      expect(music.playing, isTrue);
    });

    testWidgets('turned off in the screen, stays off at Home and next time', (
      tester,
    ) async {
      await pumpHome(tester);
      await tapSound(tester, on: true);
      await openScreen(tester);
      await tapSound(tester, on: false);
      expect(music.playing, isFalse);
      await close(tester);
      expect(music.playing, isFalse);
      await openScreen(tester);
      expect(music.playing, isFalse);
      await tapSound(tester, on: true);
      expect(music.playing, isTrue);
    });

    testWidgets('stops in the background and comes back', (tester) async {
      await pumpHome(tester);
      await openScreen(tester);
      final binding = tester.binding;
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(music.playing, isTrue);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      expect(music.playing, isFalse);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      expect(music.playing, isTrue);
    });

    testWidgets('stopped by something else, the button shows it', (
      tester,
    ) async {
      await pumpHome(tester);
      await openScreen(tester);
      music.changeElsewhere(false);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Turn sound on'), findsOneWidget);
      expect(music.playing, isFalse);
    });

    testWidgets('stops when Home goes away, as when changing tabs', (
      tester,
    ) async {
      await pumpHome(tester);
      await tapSound(tester, on: true);
      GoRouter.of(tester.element(find.byType(FourThoughtsCard))).go('/other');
      await tester.pumpAndSettle();
      expect(find.byType(FourThoughtsCard), findsNothing);
      expect(music.playing, isFalse);
    });

    testWidgets('a brand without music has no button', (tester) async {
      await pumpHome(tester, audioAsset: '');
      expect(find.byTooltip('Turn sound on'), findsNothing);
      await openScreen(tester);
      expect(find.byTooltip('Turn sound off'), findsNothing);
      expect(music.playing, isFalse);
    });
  });

  testWidgets('a brand without an image has no button to show it', (
    tester,
  ) async {
    await pumpHome(tester, location: '/thoughts?thought=0', imageAsset: '');
    expect(find.byTooltip('Show thangka'), findsNothing);
    expect(heading(fourThoughts[0]), findsOneWidget);
  });

  testWidgets('an unknown thought in a link opens the nearest one', (
    tester,
  ) async {
    await pumpHome(tester, location: '/thoughts?thought=99');
    expect(heading(fourThoughts.last), findsOneWidget);
  });

  // An overflow fails the test by itself.
  testWidgets('fits a small phone with large text', (tester) async {
    const small = Size(320, 568);
    await pumpHome(tester, textScale: 1.6, size: small);
    for (var i = 0; i < fourThoughts.length; i++) {
      await pumpHome(
        tester,
        location: '/thoughts?thought=$i',
        textScale: 1.6,
        size: small,
      );
      await tester.tapAt(const Offset(160, 300));
      await tester.pumpAndSettle();
      expect(find.text(fourThoughts[i].meaning), findsOneWidget);
    }
  });
}
