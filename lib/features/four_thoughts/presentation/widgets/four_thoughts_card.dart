import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_sound_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_buttons.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_pager.dart';
import 'package:flutter_pecha/shared/utils/helper_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// How long the card stays on a thought before it moves on by itself.
const fourThoughtsInterval = Duration(seconds: 10);

/// Leads Home: the four thoughts, one after the other, over the brand's image,
/// which stays still. Starts on a new thought each day. A tap opens the
/// reflection screen on the thought shown.
class FourThoughtsCard extends ConsumerStatefulWidget {
  const FourThoughtsCard({
    super.key,
    required this.height,
    this.now,
    this.imageAsset = Brand.fourThoughtsImage,
  });

  final double height;

  /// Pins "today"; the device clock when null.
  final DateTime? now;
  final String imageAsset;

  @override
  ConsumerState<FourThoughtsCard> createState() => _FourThoughtsCardState();
}

class _FourThoughtsCardState extends ConsumerState<FourThoughtsCard> {
  /// How far down the image its central figure sits, and how far down the card
  /// that point goes, as shares of their heights: clear of the text below.
  static const _imageFocus = 0.52;
  static const _cardFocus = 0.47;

  /// Pushes the painting's own border off the sides, as a share of the width.
  static const _imageOverhang = 0.03;

  late int _thought = fourThoughtOfDay(widget.now ?? DateTime.now());
  late final PageController _controller = fourThoughtsController(_thought);
  Timer? _timer;

  /// Kept for [dispose], where `ref` no longer works.
  late final FourThoughtsSound _sound = ref.read(
    fourThoughtsSoundProvider.notifier,
  );

  /// Off while another screen covers Home, and for people who asked for less
  /// motion or use a screen reader, which would lose its place.
  bool _movesByItself = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off while another screen covers Home.
    final inView = TickerMode.valuesOf(context).enabled;
    _sound.setHomeVisible(inView);
    _movesByItself =
        inView &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.accessibleNavigationOf(context);
    _restartTimer();
  }

  @override
  void dispose() {
    _sound.setHomeVisible(false);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_movesByItself) _timer = Timer(fourThoughtsInterval, _moveOn);
  }

  void _moveOn() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      _restartTimer();
      return;
    }
    // Its scroll end starts the next wait.
    _controller.nextPage(
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  /// Holds still under a finger, then waits the full time again.
  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification) _timer?.cancel();
    if (notification is ScrollEndNotification) _restartTimer();
    // Not for Home, whose feed loads more as it scrolls.
    return true;
  }

  void _open(int thought) => context.pushNamed(
    'home-four-thoughts',
    queryParameters: {'thought': '$thought'},
  );

  @override
  Widget build(BuildContext context) {
    final overhang = MediaQuery.sizeOf(context).width * _imageOverhang;
    return SizedBox(
      height: widget.height,
      child: ClipRect(
        child: ColoredBox(
          color: fourThoughtsBackground,
          child: Stack(
            children: [
              Positioned(
                top: widget.height * _cardFocus,
                left: -overhang,
                right: -overhang,
                child: FractionalTranslation(
                  translation: const Offset(0, -_imageFocus),
                  child: FourThoughtsImage(
                    asset: widget.imageAsset,
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 220,
                child: _BottomFade(),
              ),
              Positioned.fill(
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: PageView.builder(
                    controller: _controller,
                    onPageChanged:
                        (page) =>
                            setState(() => _thought = fourThoughtOfPage(page)),
                    itemBuilder: (context, page) {
                      final thought = fourThoughtOfPage(page);
                      return _ThoughtPage(
                        thought: fourThoughts[thought],
                        onTap: () => _open(thought),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 16,
                child: FourThoughtsDots(current: _thought),
              ),
              const Positioned(
                top: 6,
                right: 6,
                child: FourThoughtsSoundButton.home(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The words at the foot of the card. The whole page takes the tap.
class _ThoughtPage extends StatelessWidget {
  const _ThoughtPage({required this.thought, required this.onTap});

  final FourThought thought;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      onTapHint: context.l10n.four_thoughts_reflect,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          // Very large text on a small phone shrinks to fit the card.
          child: LayoutBuilder(
            builder:
                (context, constraints) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: Text(
                      withTibetanLineBreakOpportunities(thought.heading),
                      locale: const Locale('bo'),
                      textAlign: TextAlign.center,
                      style: fourThoughtsTibetanStyle.copyWith(fontSize: 28),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// Darkens the foot of the image so the text reads.
class _BottomFade extends StatelessWidget {
  const _BottomFade();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.4, 1],
          colors: [
            fourThoughtsBackground.withValues(alpha: 0),
            fourThoughtsBackground.withValues(alpha: 0.86),
            fourThoughtsBackground,
          ],
        ),
      ),
    );
  }
}
