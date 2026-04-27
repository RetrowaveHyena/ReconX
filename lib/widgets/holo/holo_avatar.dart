import 'package:flutter/material.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Hexagonal avatar tile.
///
/// Mirrors `HlAv` in `.design-source/recon-v2/project/variants/holo.jsx`
/// (lines 68 to 81). The hex is filled with a per-user gradient seeded
/// off [hue] so two contacts on screen at once never share a tone.
///
/// The source uses `oklch(0.65 0.18 hue)` to `oklch(0.35 0.15 (hue+40))`.
/// Flutter has no native OKLCH, so the closest readable approximation is
/// HSL at the same hue with luminosity tuned to land in roughly the
/// same perceived band. Hues are taken modulo 360.
///
/// When [imageProvider] is set, the picture replaces the gradient and
/// [label] is unused. Otherwise the first character of [label] is
/// rendered in the mono family at 40% of the avatar size; an empty
/// [label] suppresses the glyph entirely so the gradient hex reads as
/// an abstract empty-state mark (used by [DefaultErrorWidget]).
///
/// Setting [vr] true draws the cyan to magenta hex ring behind the
/// avatar, matching `HlAv`'s `vr` branch.
class HoloAvatar extends StatelessWidget {
  const HoloAvatar({
    super.key,
    required this.label,
    required this.hue,
    this.size = 28,
    this.vr = false,
    this.imageProvider,
  });

  final String label;
  final double hue;
  final double size;
  final bool vr;
  final ImageProvider? imageProvider;

  @override
  Widget build(BuildContext context) {
    final hueA = hue % 360;
    final hueB = (hue + 40) % 360;

    final inner = SizedBox(
      width: size,
      height: size,
      child: ClipPath(
        clipper: const HexClipper(),
        child: imageProvider != null
            ? Image(image: imageProvider!, fit: BoxFit.cover)
            : DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      HSLColor.fromAHSL(1, hueA, 0.65, 0.55).toColor(),
                      HSLColor.fromAHSL(1, hueB, 0.55, 0.30).toColor(),
                    ],
                  ),
                ),
                child: label.isEmpty
                    ? const SizedBox.shrink()
                    : Center(
                        child: Text(
                          label.characters.first.toUpperCase(),
                          style: TextStyle(
                            fontFamily: HoloType.monoFamily,
                            fontSize: size * 0.4,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
              ),
      ),
    );

    if (!vr) return inner;

    // VR ring: an inset of -2 in the source means the ring is two
    // logical pixels larger on every side and sits behind the avatar.
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Positioned(
            left: -2,
            top: -2,
            right: -2,
            bottom: -2,
            child: Opacity(
              opacity: 0.5,
              child: ClipPath(
                clipper: const HexClipper(),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [HoloColors.cyan, HoloColors.magenta],
                    ),
                  ),
                ),
              ),
            ),
          ),
          inner,
        ],
      ),
    );
  }
}
