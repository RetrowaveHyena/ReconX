import 'package:flutter/material.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Parallelogram chip / pill button.
///
/// Mirrors `HlChip` in `.design-source/recon-v2/project/variants/holo.jsx`
/// (lines 101 to 113). Two opposite corners are cut and the remaining
/// sides slant between them, leaning the whole shape forward.
///
/// [fill] swaps between an outline (transparent fill, [color] border,
/// [color] text) and a solid pill ([color] fill, no border, [HoloColors.bg]
/// text). [glow] adds the cyan / magenta neon halo via [HoloGlow]. [big]
/// promotes the padding and font from the small chip variant (5 by 10 /
/// 10pt) to the call-to-action variant (10 by 20 / 12pt).
///
/// Wrap with [GestureDetector] when [onTap] is provided so the chip is
/// tappable without losing the chamfered hit shape.
class HoloChip extends StatelessWidget {
  const HoloChip({
    super.key,
    required this.label,
    this.color,
    this.fill = false,
    this.glow = false,
    this.big = false,
    this.onTap,
  });

  final String label;
  final Color? color;
  final bool fill;
  final bool glow;
  final bool big;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = color ?? HoloColors.cyan;
    final fg = fill ? HoloColors.bg : c;
    final padding = big
        ? const EdgeInsets.symmetric(horizontal: 20, vertical: 10)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 5);
    final fontSize = big ? 12.0 : 10.0;
    const clipper = ChamferClipper.parallelogram();

    final clipped = ClipPath(
      clipper: clipper,
      child: CustomPaint(
        foregroundPainter: fill
            ? null
            : ChamferStrokePainter(clipper: clipper, color: c),
        child: ColoredBox(
          color: fill ? c : Colors.transparent,
          child: Padding(
            padding: padding,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: HoloType.monoFamily,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                letterSpacing: HoloType.ls2,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );

    Widget chip = clipped;
    if (glow) {
      chip = DecoratedBox(
        decoration: BoxDecoration(boxShadow: HoloGlow.of(c, intensity: 0.7)),
        child: chip,
      );
    }
    if (onTap != null) {
      chip = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: chip,
      );
    }
    return chip;
  }
}
