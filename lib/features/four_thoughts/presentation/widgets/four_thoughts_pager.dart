import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/domain/four_thoughts.dart';
import 'package:flutter_pecha/features/home/presentation/widgets/verse_of_day_carousel.dart';

/// Pages before the first one shown, so that the thoughts also go round
/// backwards. A whole number of rounds.
const _pagesBefore = 1000;

/// A controller for a [PageView.builder] without an item count that starts on
/// [thought].
PageController fourThoughtsController(int thought) =>
    PageController(initialPage: _pagesBefore * fourThoughts.length + thought);

/// The index in [fourThoughts] of [page].
int fourThoughtOfPage(int page) => page % fourThoughts.length;

/// Which thought is showing.
class FourThoughtsDots extends StatelessWidget {
  const FourThoughtsDots({super.key, required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: VerseOfDayPageDots(
        count: fourThoughts.length,
        current: current,
        color: AppColors.surfaceWhite,
      ),
    );
  }
}
