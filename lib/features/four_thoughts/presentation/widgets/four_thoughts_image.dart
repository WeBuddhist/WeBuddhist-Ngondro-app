import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/core/theme/font_config.dart';

/// Behind the painting, and in its place when there is none.
const fourThoughtsBackground = Color(0xFF2E0B13);

/// Jomolhari, bundled with the app, so Tibetan shows offline too.
const fourThoughtsTibetanStyle = TextStyle(
  fontFamily: 'WBTibetanUchen',
  fontSize: 20,
  height: AppFontConfig.tibetanContentLineHeight,
  leadingDistribution: AppFontConfig.tibetanLeadingDistribution,
  color: AppColors.surfaceWhite,
);

/// Softer than white, for the English under the Tibetan.
const fourThoughtsSecondaryText = Color(0xFFF1DDCB);

/// The brand's image for the four thoughts, decoded for the screen's width: the
/// file is far larger than a phone needs. Nothing when [asset] is empty or
/// can't be read, so [fourThoughtsBackground] shows.
class FourThoughtsImage extends StatelessWidget {
  const FourThoughtsImage({
    super.key,
    required this.asset,
    required this.fit,
    this.sharpness = 1,
  });

  final String asset;
  final BoxFit fit;

  /// How many times the screen's width to decode, for zooming in.
  final double sharpness;

  @override
  Widget build(BuildContext context) {
    if (asset.isEmpty) return const SizedBox.shrink();
    final width =
        MediaQuery.sizeOf(context).width *
        MediaQuery.devicePixelRatioOf(context) *
        sharpness;
    return Image(
      image: ResizeImage(
        AssetImage(asset),
        width: width.ceil(),
        policy: ResizeImagePolicy.fit,
      ),
      fit: fit,
      excludeFromSemantics: true,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  }
}
