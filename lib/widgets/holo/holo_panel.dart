import 'package:flutter/material.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Per-corner chamfer description for [HoloPanel].
///
/// The default constructor takes each corner explicitly. The signature
/// Holo shape (search box, most dialog wrappers, requests panel at
/// holo.jsx:163) is top-left + bottom-right; reach for the
/// [HoloChamfer.opposite] convenience instead of spelling four args.
class HoloChamfer {
  const HoloChamfer({
    this.topLeft = 0,
    this.topRight = 0,
    this.bottomRight = 0,
    this.bottomLeft = 0,
  });

  /// Top-left and bottom-right cut at [size]. The default Holo panel.
  const HoloChamfer.opposite({double size = 8})
      : topLeft = size,
        topRight = 0,
        bottomRight = size,
        bottomLeft = 0;

  /// All four corners cut at [size].
  const HoloChamfer.all({double size = 8})
      : topLeft = size,
        topRight = size,
        bottomRight = size,
        bottomLeft = size;

  final double topLeft;
  final double topRight;
  final double bottomRight;
  final double bottomLeft;

  ChamferClipper get clipper => ChamferClipper(
        topLeft: topLeft,
        topRight: topRight,
        bottomRight: bottomRight,
        bottomLeft: bottomLeft,
      );
}

/// Translucent chamfered surface used for search inputs, request
/// banners, profile cards, and the auth form. See holo.jsx:157, 163,
/// 302, 461.
///
/// [color] is the fill (defaults to [HoloColors.glass]); [accent] is
/// the border colour (defaults to [HoloColors.line2]). The magenta
/// requests variant is `accent: HoloColors.magenta` with a low-alpha
/// magenta fill. [glow] casts a soft halo behind the panel; the halo
/// is rectangular at the bounding box, which reads cleanly under the
/// chamfer at the blur radii [HoloGlow] uses.
class HoloPanel extends StatelessWidget {
  const HoloPanel({
    super.key,
    required this.child,
    this.padding,
    this.color = HoloColors.glass,
    this.accent = HoloColors.line2,
    this.borderWidth = 1,
    this.chamfer = const HoloChamfer.opposite(),
    this.glow,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color color;
  final Color accent;
  final double borderWidth;
  final HoloChamfer chamfer;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    final clipper = chamfer.clipper;
    Widget panel = ClipPath(
      clipper: clipper,
      child: CustomPaint(
        // Skia centres the stroke on the path; the clip removes the
        // outer half. Pass twice the visible width to compensate.
        foregroundPainter: ChamferStrokePainter(
          clipper: clipper,
          color: accent,
          strokeWidth: borderWidth * 2,
        ),
        child: ColoredBox(
          color: color,
          child: padding == null
              ? child
              : Padding(padding: padding!, child: child),
        ),
      ),
    );

    if (glow != null) {
      panel = DecoratedBox(
        decoration: BoxDecoration(boxShadow: HoloGlow.of(glow!)),
        child: panel,
      );
    }
    return panel;
  }
}
