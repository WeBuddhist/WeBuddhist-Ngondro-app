import 'package:flutter/material.dart';
import 'package:flutter_pecha/features/four_thoughts/presentation/widgets/four_thoughts_image.dart';

/// The whole image, to look at closely: pinch or double tap to zoom, drag to
/// move around. It zooms inside the frame it fills when whole, so nothing
/// around it gets covered.
class FourThoughtsZoom extends StatefulWidget {
  const FourThoughtsZoom({super.key, required this.asset});

  final String asset;

  @override
  State<FourThoughtsZoom> createState() => _FourThoughtsZoomState();
}

class _FourThoughtsZoomState extends State<FourThoughtsZoom>
    with SingleTickerProviderStateMixin {
  /// About as far as Ngondro's file stays clear on a phone.
  static const _maxScale = 3.0;

  final _view = TransformationController();
  late final AnimationController _animation;
  Matrix4Tween? _move;
  Offset _tapped = Offset.zero;

  @override
  void initState() {
    super.initState();
    // Not on first use: closed without a zoom, that would be in [dispose],
    // where a ticker can't be made.
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addListener(_onAnimate);
  }

  @override
  void dispose() {
    _animation.dispose();
    _view.dispose();
    super.dispose();
  }

  void _onAnimate() {
    final move = _move;
    if (move == null) return;
    _view.value = move.transform(
      Curves.easeInOutCubic.transform(_animation.value),
    );
  }

  /// In on the spot tapped, or back to the whole image.
  void _onDoubleTap() {
    final target = Matrix4.identity();
    if (_view.value.getMaxScaleOnAxis() < 1.05) {
      // The spot stays under the finger.
      target
        ..translateByDouble(
          _tapped.dx * (1 - _maxScale),
          _tapped.dy * (1 - _maxScale),
          0,
          1,
        )
        ..scaleByDouble(_maxScale, _maxScale, _maxScale, 1);
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      _view.value = target;
      return;
    }
    _move = Matrix4Tween(begin: _view.value.clone(), end: target);
    _animation.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _view,
      minScale: 1,
      maxScale: _maxScale,
      // A finger takes over from a zoom still under way.
      onInteractionStart: (_) => _animation.stop(),
      child: GestureDetector(
        onDoubleTapDown: (details) => _tapped = details.localPosition,
        onDoubleTap: _onDoubleTap,
        child: Stack(
          children: [
            // Already loaded, and gives the frame its size; the sharp one
            // lands on top when it's ready.
            FourThoughtsImage(asset: widget.asset, fit: BoxFit.contain),
            Positioned.fill(
              child: FourThoughtsImage(
                asset: widget.asset,
                fit: BoxFit.contain,
                sharpness: _maxScale,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
