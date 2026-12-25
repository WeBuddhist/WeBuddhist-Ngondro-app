import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_pecha/core/brand/brand.dart';
import 'package:flutter_pecha/core/config/router/app_routes.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_sound_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_buttons.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_pager.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_zoom.dart';
import 'package:flutter_pecha/features/mala/presentation/widgets/mantra_marquee.dart';
import 'package:flutter_pecha/shared/utils/helper_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The four thoughts, one at a time: the Tibetan verse over the darkened image,
/// with its English after a tap, or the whole image with the verse moving along
/// below. Nothing here is counted or saved.
class FourThoughtsScreen extends ConsumerStatefulWidget {
  const FourThoughtsScreen({
    super.key,
    this.initialThought = 0,
    this.imageAsset = Brand.fourThoughtsImage,
  });

  final int initialThought;
  final String imageAsset;

  @override
  ConsumerState<FourThoughtsScreen> createState() => _FourThoughtsScreenState();
}

class _FourThoughtsScreenState extends ConsumerState<FourThoughtsScreen> {
  static const _sidePadding = 20.0;

  late int _thought = widget.initialThought.clamp(0, fourThoughts.length - 1);
  late final PageController _controller = fourThoughtsController(_thought);
  bool _imageOnly = false;

  /// Stays as it is from one thought to the next.
  bool _showEnglish = false;

  /// Kept for [dispose], where `ref` no longer works.
  late final FourThoughtsSound _sound = ref.read(
    fourThoughtsSoundProvider.notifier,
  );

  @override
  void initState() {
    super.initState();
    _sound.setScreenOpen(true);
  }

  @override
  void dispose() {
    _sound.setScreenOpen(false);
    _controller.dispose();
    super.dispose();
  }

  /// Opened by a link, there is no page below to go back to.
  void _close() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: fourThoughtsBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (!_imageOnly) ...[
              FourThoughtsImage(asset: widget.imageAsset, fit: BoxFit.cover),
              ColoredBox(color: fourThoughtsBackground.withValues(alpha: 0.84)),
            ],
            SafeArea(
              minimum: const EdgeInsets.only(top: 12, bottom: 20),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _sidePadding,
                    ),
                    child: Row(
                      children: [
                        FourThoughtsRoundButton(
                          icon: AppAssets.x,
                          label: l10n.close,
                          onPressed: _close,
                        ),
                        const Spacer(),
                        const FourThoughtsSoundButton.screen(),
                        if (widget.imageAsset.isNotEmpty)
                          FourThoughtsRoundButton(
                            icon:
                                _imageOnly
                                    ? AppAssets.textLetter
                                    : AppAssets.image,
                            label:
                                _imageOnly
                                    ? l10n.four_thoughts_show_verse
                                    : l10n.four_thoughts_show_image,
                            onPressed:
                                () => setState(() => _imageOnly = !_imageOnly),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    // Hidden, not removed, so the words come back on the
                    // thought they left.
                    child: Stack(
                      children: [
                        Visibility(
                          maintainState: true,
                          maintainAnimation: true,
                          maintainSize: true,
                          visible: !_imageOnly,
                          child: Column(
                            children: [
                              Expanded(
                                child: PageView.builder(
                                  controller: _controller,
                                  onPageChanged:
                                      (page) => setState(
                                        () =>
                                            _thought = fourThoughtOfPage(page),
                                      ),
                                  itemBuilder:
                                      (_, page) => _ThoughtText(
                                        thought:
                                            fourThoughts[fourThoughtOfPage(
                                              page,
                                            )],
                                        showEnglish: _showEnglish,
                                        onTap:
                                            () => setState(
                                              () =>
                                                  _showEnglish = !_showEnglish,
                                            ),
                                      ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              FourThoughtsDots(current: _thought),
                            ],
                          ),
                        ),
                        if (_imageOnly)
                          _WholeImage(
                            asset: widget.imageAsset,
                            thought: fourThoughts[_thought],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The image, and below it, in a place of its own, the verse moving along.
class _WholeImage extends StatelessWidget {
  const _WholeImage({required this.asset, required this.thought});

  final String asset;
  final FourThought thought;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Expanded(
          child: Align(
            // A little up, away from the verse.
            alignment: const Alignment(0, -0.6),
            child: Semantics(
              image: true,
              label: context.l10n.four_thoughts_image_label,
              child: FourThoughtsZoom(asset: asset),
            ),
          ),
        ),
        // Held still it would show only the first words; the whole verse is
        // one tap away.
        if (!MediaQuery.disableAnimationsOf(context)) ...[
          const SizedBox(height: 8),
          _MovingVerse(thought: thought),
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.045),
        ],
      ],
    );
  }
}

/// The verse as one line that keeps moving from right to left.
class _MovingVerse extends StatelessWidget {
  const _MovingVerse({required this.thought});

  final FourThought thought;

  @override
  Widget build(BuildContext context) {
    return MantraMarquee(
      text: thought.verse.join(' '),
      style: fourThoughtsTibetanStyle.copyWith(fontSize: 26),
      speedFactor: 0.65,
      gap: 96,
    );
  }
}

/// Centred when it fits, scrolls when it doesn't. A tap shows or hides the
/// English below the Tibetan.
class _ThoughtText extends StatelessWidget {
  const _ThoughtText({
    required this.thought,
    required this.showEnglish,
    required this.onTap,
  });

  final FourThought thought;
  final bool showEnglish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Semantics(
          button: true,
          onTapHint:
              showEnglish ? null : context.l10n.event_prayer_see_translation,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _FourThoughtsScreenState._sidePadding,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    withTibetanLineBreakOpportunities(thought.heading),
                    locale: const Locale('bo'),
                    textAlign: TextAlign.center,
                    style: fourThoughtsTibetanStyle.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    withTibetanLineBreakOpportunities(thought.verse.join('\n')),
                    locale: const Locale('bo'),
                    textAlign: TextAlign.center,
                    style: fourThoughtsTibetanStyle,
                  ),
                  AnimatedSize(
                    duration:
                        MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child:
                        showEnglish
                            ? Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: Text(
                                thought.meaning,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: AppFontConfig.getFontFamily(
                                    'en',
                                    FontType.content,
                                  ),
                                  fontSize: 17,
                                  height: 1.45,
                                  color: fourThoughtsSecondaryText,
                                ),
                              ),
                            )
                            : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
