import 'package:flutter/material.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Custom-paint primitives for the Holo redesign.
///
/// What lives in this file:
///
/// * Two clip shapes: [HexClipper] for avatars, [ChamferClipper] for
///   chips, panels, and message bubbles.
/// * [HexGridPainter] and its [HexGridBackground] wrapper for the faint
///   hex lattice that sits behind every surface.
/// * [HoloGlow] for the cyan / magenta halos, plus [HoloBackground] which
///   composes the gradient floor, two radial blooms, and the lattice into
///   one widget every Holo screen wraps with.
///
/// Coordinates and colours mirror
/// `.design-source/recon-v2/project/variants/holo.jsx`. Line-number
/// references in the docs below are anchors into that file, not specs.

/// Point-up hexagon clipper used for avatars.
///
/// The CSS clip-path the holo.jsx prototype uses
/// (`polygon(50% 0%, 100% 25%, 100% 75%, 50% 100%, 0% 75%, 0% 25%)`) is
/// a hex inscribed in a 1:1 box but is geometrically irregular: top and
/// bottom points sit at 0.5 from centre while the side vertices sit at
/// roughly 0.559. Rendered in Flutter the difference reads as visibly
/// horizontally squished. We deviate from the CSS source here and inset
/// the side vertices by `(1 - sqrt(3)/2) / 2` of the box width so the
/// hex is regular within a square box.
///
/// [inset] shrinks the hex inside its bounding box by the given number of
/// logical pixels on every side. The default of 0 fills the box; a positive
/// value is useful when a slightly-larger clip is stacked behind the avatar
/// to render the cyan/magenta gradient ring (holo.jsx:78 `inset: -2`).
class HexClipper extends CustomClipper<Path> {
  const HexClipper({this.inset = 0});

  final double inset;

  // (1 - sqrt(3)/2) / 2. The side vertices sit this fraction in from
  // the bounding rect's left/right edges to make the hex regular.
  static const double _sideOffsetFrac = 0.06698729810778065;

  @override
  Path getClip(Size size) {
    final r = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final cx = r.center.dx;
    final xLeft = r.left + r.width * _sideOffsetFrac;
    final xRight = r.right - r.width * _sideOffsetFrac;
    return Path()
      ..moveTo(cx, r.top)
      ..lineTo(xRight, r.top + r.height * 0.25)
      ..lineTo(xRight, r.top + r.height * 0.75)
      ..lineTo(cx, r.bottom)
      ..lineTo(xLeft, r.top + r.height * 0.75)
      ..lineTo(xLeft, r.top + r.height * 0.25)
      ..close();
  }

  @override
  bool shouldReclip(covariant HexClipper old) => inset != old.inset;
}

/// Diagonal selector for [ChamferClipper.parallelogram]. Names match the
/// two corners that get cut.
enum ChamferDiagonal { tlbr, trbl }

/// Chamfered (corner-cut) rectangle clipper. Two variants:
///
/// * Notched (default constructor): cut any subset of corners; the
///   remaining sides stay orthogonal. Input pills, panel notches, and
///   message bubbles (holo.jsx:157, 268-270).
/// * Parallelogram ([ChamferClipper.parallelogram]): cut two opposite
///   corners and slant the remaining sides between them. Chips and
///   pill buttons (holo.jsx:109).
class ChamferClipper extends CustomClipper<Path> {
  /// Notched rectangle. Each argument is the chamfer size (logical px) for
  /// that corner; the default of 0 leaves the corner square. Edges between
  /// chamfered corners stay orthogonal, producing a 4..8 sided polygon.
  const ChamferClipper({
    this.topLeft = 0,
    this.topRight = 0,
    this.bottomRight = 0,
    this.bottomLeft = 0,
  }) : _parallelogram = false;

  /// Parallelogram chip with two diagonally-opposite corners cut.
  /// The remaining sides slant between the cuts; pick the diagonal with
  /// [diagonal].
  const ChamferClipper.parallelogram({
    double size = 8,
    ChamferDiagonal diagonal = ChamferDiagonal.tlbr,
  })  : topLeft = diagonal == ChamferDiagonal.tlbr ? size : 0,
        topRight = diagonal == ChamferDiagonal.trbl ? size : 0,
        bottomRight = diagonal == ChamferDiagonal.tlbr ? size : 0,
        bottomLeft = diagonal == ChamferDiagonal.trbl ? size : 0,
        _parallelogram = true;

  final double topLeft;
  final double topRight;
  final double bottomRight;
  final double bottomLeft;
  final bool _parallelogram;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    if (_parallelogram) {
      if (topLeft > 0) {
        // Cut TL + BR. Top edge starts inset by [topLeft]; bottom edge
        // ends inset by [bottomRight]; left and right sides slant.
        path
          ..moveTo(topLeft, 0)
          ..lineTo(w, 0)
          ..lineTo(w - bottomRight, h)
          ..lineTo(0, h);
      } else {
        // Cut TR + BL. Mirror image of the above.
        path
          ..moveTo(0, 0)
          ..lineTo(w - topRight, 0)
          ..lineTo(w, h)
          ..lineTo(bottomLeft, h);
      }
      return path..close();
    }

    // Notched: walk the perimeter clockwise from the top-left corner,
    // emitting two points instead of one wherever a chamfer applies.
    path.moveTo(topLeft, 0);
    if (topRight > 0) {
      path
        ..lineTo(w - topRight, 0)
        ..lineTo(w, topRight);
    } else {
      path.lineTo(w, 0);
    }
    if (bottomRight > 0) {
      path
        ..lineTo(w, h - bottomRight)
        ..lineTo(w - bottomRight, h);
    } else {
      path.lineTo(w, h);
    }
    if (bottomLeft > 0) {
      path
        ..lineTo(bottomLeft, h)
        ..lineTo(0, h - bottomLeft);
    } else {
      path.lineTo(0, h);
    }
    if (topLeft > 0) {
      // Final leg of the TL chamfer; close() draws back to (topLeft, 0).
      path.lineTo(0, topLeft);
    }
    return path..close();
  }

  @override
  bool shouldReclip(covariant ChamferClipper old) =>
      topLeft != old.topLeft ||
      topRight != old.topRight ||
      bottomRight != old.bottomRight ||
      bottomLeft != old.bottomLeft ||
      _parallelogram != old._parallelogram;
}

/// Faint hex-grid overlay painter, mirroring the SVG backdrop at
/// holo.jsx:60-66. Each tile draws one point-up hexagon plus the two
/// upper diagonals (drawn coincident with the hex's upper edges so they
/// render as slightly heavier strokes). Tiles repeat to fill the painted
/// area. Defaults match the source SVG: 60x52 tile, cyan stroke at 6%
/// alpha, 0.5px line width.
class HexGridPainter extends CustomPainter {
  const HexGridPainter({
    this.color = const Color.fromRGBO(94, 226, 255, 0.06),
    this.tileWidth = 60,
    this.tileHeight = 52,
  });

  final Color color;
  final double tileWidth;
  final double tileHeight;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    final cols = (size.width / tileWidth).ceil();
    final rows = (size.height / tileHeight).ceil();
    final w = tileWidth;
    final h = tileHeight;
    // 17/52 and 35/52 are picked from the source SVG; preserved as
    // proportions so the shape stays correct at non-default tile sizes.
    final yTop = h * (17 / 52);
    final yBot = h * (35 / 52);
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final x = c * w;
        final y = r * h;
        final hex = Path()
          ..moveTo(x + w * 0.5, y)
          ..lineTo(x + w, y + yTop)
          ..lineTo(x + w, y + yBot)
          ..lineTo(x + w * 0.5, y + h)
          ..lineTo(x, y + yBot)
          ..lineTo(x, y + yTop)
          ..close();
        canvas
          ..drawPath(hex, paint)
          ..drawLine(Offset(x, y + yTop), Offset(x + w * 0.5, y), paint)
          ..drawLine(Offset(x + w, y + yTop), Offset(x + w * 0.5, y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant HexGridPainter old) =>
      color != old.color ||
      tileWidth != old.tileWidth ||
      tileHeight != old.tileHeight;
}

/// Widget wrapper around [HexGridPainter] that draws the lattice as a
/// foreground painter (i.e. over [child], not behind it).
class HexGridBackground extends StatelessWidget {
  const HexGridBackground({
    super.key,
    this.child,
    this.color = const Color.fromRGBO(94, 226, 255, 0.06),
  });

  final Widget? child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: HexGridPainter(color: color),
      child: child ?? const SizedBox.expand(),
    );
  }
}

/// Strokes a [ChamferClipper] outline. Pair with `ClipPath(clipper: ...)`
/// so the visible stroke is half-width (Skia draws half inside, half
/// outside the path; the clip removes the outside half). Pass twice the
/// intended stroke width to compensate.
class ChamferStrokePainter extends CustomPainter {
  const ChamferStrokePainter({
    required this.clipper,
    required this.color,
    this.strokeWidth = 2,
  });

  final ChamferClipper clipper;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawPath(clipper.getClip(size), paint);
  }

  @override
  bool shouldRepaint(covariant ChamferStrokePainter old) =>
      color != old.color ||
      strokeWidth != old.strokeWidth ||
      clipper != old.clipper;
}

/// Cyan / magenta neon halo helper. Returns the [BoxShadow] list used in
/// holo.jsx for chip glow (line 111), unread badges (line 195), and typing
/// dots (line 277). [intensity] linearly scales alpha (0.33..0.55) and
/// blur radius (6..14) between 0 and 1.
class HoloGlow {
  const HoloGlow._();

  /// Single soft halo. Default intensity matches the holo.jsx chip glow.
  static List<BoxShadow> of(Color color, {double intensity = 0.5}) {
    final t = intensity.clamp(0.0, 1.0);
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.33 + t * 0.22),
        blurRadius: 6 + t * 8,
      ),
    ];
  }
}

/// Composed Holo screen backdrop. Stacks, bottom to top:
///
/// 1. `bg -> bg2` linear gradient floor (holo.jsx:56).
/// 2. Cyan radial bloom near the top-left (holo.jsx:54).
/// 3. Magenta radial bloom near the bottom-right (holo.jsx:55).
/// 4. [HexGridBackground] lattice at 70% opacity (holo.jsx:124).
/// 5. [child].
///
/// Wrap every Holo screen with this so screens do not redraw the
/// background each time.
class HoloBackground extends StatelessWidget {
  const HoloBackground({super.key, required this.child});

  final Widget child;

  // Bloom stop colours. Private so this widget stays the only owner of
  // the backdrop palette.
  static const Color _cyanBloom = Color.fromRGBO(94, 226, 255, 0.08);
  static const Color _magentaBloom = Color.fromRGBO(255, 94, 213, 0.06);

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [HoloColors.bg, HoloColors.bg2],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.6, -1.0),
              radius: 0.9,
              colors: [_cyanBloom, Colors.transparent],
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.6, 1.0),
              radius: 0.9,
              colors: [_magentaBloom, Colors.transparent],
            ),
          ),
        ),
        const Opacity(
          opacity: 0.7,
          child: HexGridBackground(),
        ),
        child,
      ],
    );
  }
}
