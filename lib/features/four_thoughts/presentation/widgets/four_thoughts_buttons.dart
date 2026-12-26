import 'package:flutter/material.dart';
import 'package:flutter_pecha/core/constants/app_assets.dart';
import 'package:flutter_pecha/core/extensions/context_ext.dart';
import 'package:flutter_pecha/core/theme/app_colors.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/providers/four_thoughts_sound_provider.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads on the bare image as well as on the darkened one.
class FourThoughtsRoundButton extends StatelessWidget {
  const FourThoughtsRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;

  /// For screen readers, and shown on a long press.
  final String label;
  final VoidCallback onPressed;

  static const _size = 34.0;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon, size: 18),
      style: IconButton.styleFrom(
        backgroundColor: fourThoughtsBackground.withValues(alpha: 0.8),
        foregroundColor: AppColors.surfaceWhite,
        padding: EdgeInsets.zero,
        minimumSize: const Size.square(_size),
        fixedSize: const Size.square(_size),
        // Looks small, but still takes taps on 48 points.
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

/// A speaker, crossed out while the sound is off. Nothing for a brand without
/// music.
class FourThoughtsSoundButton extends ConsumerWidget {
  /// On the Home card.
  const FourThoughtsSoundButton.home({super.key}) : _onHome = true;

  /// In the reflection screen.
  const FourThoughtsSoundButton.screen({super.key}) : _onHome = false;

  final bool _onHome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(fourThoughtsAudioProvider).isEmpty) {
      return const SizedBox.shrink();
    }
    final sound = ref.watch(fourThoughtsSoundProvider);
    final isOn = _onHome ? sound.home : sound.screen;
    final l10n = context.l10n;
    return FourThoughtsRoundButton(
      icon: isOn ? AppAssets.speakerSimpleHigh : AppAssets.speakerSimpleSlash,
      label: isOn ? l10n.four_thoughts_sound_off : l10n.four_thoughts_sound_on,
      onPressed: () {
        final notifier = ref.read(fourThoughtsSoundProvider.notifier);
        _onHome ? notifier.toggleHome() : notifier.toggleScreen();
      },
    );
  }
}
