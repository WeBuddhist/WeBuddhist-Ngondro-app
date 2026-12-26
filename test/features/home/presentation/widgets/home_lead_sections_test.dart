import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/l10n/generated/app_localizations.dart';
import 'package:flutter_pecha/features/group_profile/domain/entities/group_event.dart';
import 'package:flutter_pecha/features/home/presentation/providers/home_live_events_provider.dart';
import 'package:flutter_pecha/features/home/presentation/widgets/home_lead_sections.dart';
import 'package:flutter_pecha/features/home/presentation/widgets/home_live_events_section.dart';
import 'package:flutter_pecha/features/home/presentation/widgets/verse_of_day_skeleton.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// What [homeLiveNowProvider] gives, changed by each test.
final _liveNow = StateProvider<List<GroupEvent>>((ref) => const []);

/// What [homeLiveSettledProvider] gives: known at once unless a test says.
final _settled = StateProvider<bool>((ref) => true);

const _live = [GroupEvent(id: 'e1', groupId: 'g1', title: 'Morning prayers')];

/// Stands in for the verse-of-the-day carousel: a pager whose page lives in
/// its own state, as the carousel's does.
class _VersePager extends StatelessWidget {
  const _VersePager();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 100,
    child: PageView(children: [for (var i = 0; i < 3; i++) Text('Verse $i')]),
  );
}

void main() {
  late ProviderContainer container;

  Future<void> pump(
    WidgetTester tester, {
    bool settled = true,
    Widget? fourThoughts,
  }) async {
    container = ProviderContainer(
      overrides: [
        homeLiveNowProvider.overrideWith((ref) => ref.watch(_liveNow)),
        homeLiveSettledProvider.overrideWith((ref) => ref.watch(_settled)),
        _settled.overrideWith((ref) => settled),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: HomeLeadSections(
                fourThoughts: fourThoughts,
                verseOfDay: const _VersePager(),
                shortcuts: const Text('Shortcuts'),
                myPractices: const Text('My practices'),
                myEvents: const Text('Events'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Sets what is live now; the live dot never settles, so pump once.
  Future<void> setLive(WidgetTester tester, List<GroupEvent> events) async {
    container.read(_liveNow.notifier).state = events;
    await tester.pump();
  }

  /// The labels of [texts] from the top of the screen down.
  List<String> order(WidgetTester tester, List<String> texts) =>
      [...texts]..sort(
        (a, b) => tester
            .getTopLeft(find.text(a))
            .dy
            .compareTo(tester.getTopLeft(find.text(b)).dy),
      );

  /// Swipes the verse pager on to its last page.
  Future<void> swipeToLastVerse(WidgetTester tester) async {
    for (var i = 0; i < 2; i++) {
      await tester.drag(find.byType(PageView).last, const Offset(-600, 0));
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Verse 2'), findsOneWidget);
  }

  testWidgets('with nothing live, the verse of the day leads', (tester) async {
    await pump(tester);
    expect(find.byType(HomeLiveEventsSection), findsNothing);
    expect(order(tester, ['Events', 'My practices', 'Verse 0', 'Shortcuts']), [
      'Verse 0',
      'Shortcuts',
      'My practices',
      'Events',
    ]);
  });

  testWidgets('with a session live, it leads and the verse moves down', (
    tester,
  ) async {
    await pump(tester);
    await setLive(tester, _live);
    expect(find.byType(HomeLiveEventCard), findsOneWidget);
    expect(
      order(tester, [
        'Events',
        'Verse 0',
        'My practices',
        'Shortcuts',
        'Live Events',
      ]),
      ['Live Events', 'Shortcuts', 'My practices', 'Verse 0', 'Events'],
    );
  });

  testWidgets('the verse keeps its page as sessions start and end', (
    tester,
  ) async {
    await pump(tester);
    await swipeToLastVerse(tester);

    await setLive(tester, _live);
    expect(find.text('Verse 2'), findsOneWidget);
    expect(find.text('Verse 0'), findsNothing);
    expect(order(tester, ['Verse 2', 'My practices', 'Live Events']), [
      'Live Events',
      'My practices',
      'Verse 2',
    ]);

    await setLive(tester, const []);
    expect(find.byType(HomeLiveEventsSection), findsNothing);
    expect(find.text('Verse 2'), findsOneWidget);
    expect(find.text('Verse 0'), findsNothing);
    expect(order(tester, ['Shortcuts', 'Verse 2']), ['Verse 2', 'Shortcuts']);
  });

  group('on a first load', () {
    testWidgets('holds the verse\'s place until Home knows what is live', (
      tester,
    ) async {
      await pump(tester, settled: false);
      expect(find.byType(VerseOfDaySkeleton), findsOneWidget);
      expect(find.text('Verse 0'), findsNothing);
      expect(find.byType(HomeLiveEventsSection), findsNothing);

      // A session turns out to be live: it leads, and the verse shows for
      // the first time below My practices, without having been on top.
      container.read(_liveNow.notifier).state = _live;
      container.read(_settled.notifier).state = true;
      await tester.pump();
      expect(find.byType(VerseOfDaySkeleton), findsNothing);
      expect(order(tester, ['Verse 0', 'My practices', 'Live Events']), [
        'Live Events',
        'My practices',
        'Verse 0',
      ]);
    });

    testWidgets('with nothing live, the verse takes the placeholder\'s place', (
      tester,
    ) async {
      await pump(tester, settled: false);
      container.read(_settled.notifier).state = true;
      await tester.pump();
      expect(find.byType(VerseOfDaySkeleton), findsNothing);
      expect(order(tester, ['Shortcuts', 'Verse 0']), ['Verse 0', 'Shortcuts']);
    });

    testWidgets('stops waiting after the timeout and leads with the verse', (
      tester,
    ) async {
      await pump(tester, settled: false);
      await tester.pump(homeLiveSettleTimeout - const Duration(seconds: 1));
      expect(find.byType(VerseOfDaySkeleton), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(VerseOfDaySkeleton), findsNothing);
      expect(order(tester, ['Shortcuts', 'Verse 0']), ['Verse 0', 'Shortcuts']);
    });

    testWidgets('a later reload does not bring the placeholder back', (
      tester,
    ) async {
      await pump(tester);
      container.read(_settled.notifier).state = false;
      await tester.pump();
      expect(find.byType(VerseOfDaySkeleton), findsNothing);
      expect(find.text('Verse 0'), findsOneWidget);
    });
  });

  testWidgets('the four thoughts always lead, and wait for nothing', (
    tester,
  ) async {
    const labels = ['Events', 'Verse 0', 'My practices', 'Four thoughts'];
    const expected = ['Four thoughts', 'My practices', 'Verse 0', 'Events'];
    await pump(
      tester,
      settled: false,
      fourThoughts: const Text('Four thoughts'),
    );
    expect(find.byType(VerseOfDaySkeleton), findsNothing);
    expect(order(tester, labels), expected);

    await setLive(tester, _live);
    expect(order(tester, labels), expected);
    expect(order(tester, ['Shortcuts', 'Live Events', 'Four thoughts']), [
      'Four thoughts',
      'Live Events',
      'Shortcuts',
    ]);
  });
}
