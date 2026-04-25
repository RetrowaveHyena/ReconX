import 'package:flutter/material.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Visual canvas for the paint primitives in `lib/theme/holo_paint.dart`,
/// rendered inside a [HoloBackground]. Sections cover hex avatars (with
/// and without the gradient ring), parallelogram chips, notched panel
/// variants, message bubbles, the grid in isolation, and the glow ramp
/// in cyan and magenta. Boot via `lib/main_holo_paint_preview.dart`:
///
///     flutter run -d chrome -t lib/main_holo_paint_preview.dart
class HoloPaintPreview extends StatelessWidget {
  const HoloPaintPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HoloColors.bg,
      body: HoloBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(48, 36, 48, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _Header(),
                SizedBox(height: 32),
                _Section(title: 'HEX AVATARS', child: _AvatarRow()),
                SizedBox(height: 24),
                _Section(
                  title: 'CHAMFER - PARALLELOGRAM CHIPS',
                  child: _ChipRow(),
                ),
                SizedBox(height: 24),
                _Section(
                  title: 'CHAMFER - NOTCHED PANELS',
                  child: _NotchRow(),
                ),
                SizedBox(height: 24),
                _Section(
                  title: 'CHAMFER - MESSAGE BUBBLES',
                  child: _MessageRow(),
                ),
                SizedBox(height: 24),
                _Section(title: 'HEX GRID', child: _GridRow()),
                SizedBox(height: 24),
                _Section(title: 'HOLO GLOW', child: _GlowRow()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          '${HoloGlyphs.diamondOutline} HOLO PAINT PRIMITIVES',
          style: TextStyle(
            fontFamily: HoloType.monoFamily,
            color: HoloColors.cyan,
            fontSize: 11,
            letterSpacing: HoloType.ls3,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Clippers, painter, glow, background',
          style: TextStyle(
            fontFamily: HoloType.displayFamily,
            color: HoloColors.text,
            fontSize: 32,
            letterSpacing: -0.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Visual smoke test for lib/theme/holo_paint.dart.',
          style: TextStyle(
            fontFamily: HoloType.bodyFamily,
            color: HoloColors.dim,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: HoloColors.panel,
        border: Border.all(color: HoloColors.line2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${HoloGlyphs.diamondFilled} $title',
            style: const TextStyle(
              fontFamily: HoloType.monoFamily,
              color: HoloColors.cyan,
              fontSize: 10,
              letterSpacing: HoloType.ls25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

// Avatars: bare hex, hex with cyan/magenta gradient ring (the `inset: -2`
// pattern), and a larger hex showing the inscribed-inset use case.
class _AvatarRow extends StatelessWidget {
  const _AvatarRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 32,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: const [
        _AvatarTile(label: 'plain', size: 56),
        _AvatarTile(label: 'ring (vr)', size: 56, ring: true),
        _AvatarTile(label: 'plain 96', size: 96),
        _AvatarTile(label: 'ring 96', size: 96, ring: true),
        _AvatarTile(label: 'inset 6', size: 96, insetDemo: true),
      ],
    );
  }
}

class _AvatarTile extends StatelessWidget {
  const _AvatarTile({
    required this.label,
    required this.size,
    this.ring = false,
    this.insetDemo = false,
  });

  final String label;
  final double size;
  final bool ring;
  final bool insetDemo;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (ring)
                ClipPath(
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
              Padding(
                padding: EdgeInsets.all(ring ? 2 : 0),
                child: ClipPath(
                  clipper: HexClipper(inset: insetDemo ? 6 : 0),
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1E3A5F), Color(0xFF0F1F3A)],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'A',
                      style: TextStyle(
                        fontFamily: HoloType.monoFamily,
                        color: HoloColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: size * 0.4,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: _captionStyle),
      ],
    );
  }
}

// Chips: parallelogram in both diagonals, filled and outlined, with an
// optional glow on one to spot-check [HoloGlow].
class _ChipRow extends StatelessWidget {
  const _ChipRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: const [
        _Chip(label: 'JOIN', diagonal: ChamferDiagonal.tlbr, fill: true),
        _Chip(
          label: 'WARP IN',
          diagonal: ChamferDiagonal.tlbr,
          fill: true,
          glow: true,
        ),
        _Chip(label: 'PROFILE', diagonal: ChamferDiagonal.tlbr),
        _Chip(
          label: 'CANCEL',
          diagonal: ChamferDiagonal.trbl,
          color: HoloColors.magenta,
        ),
        _Chip(
          label: 'INSPECT',
          diagonal: ChamferDiagonal.trbl,
          color: HoloColors.dim,
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.diagonal,
    this.color = HoloColors.cyan,
    this.fill = false,
    this.glow = false,
  });

  final String label;
  final ChamferDiagonal diagonal;
  final Color color;
  final bool fill;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final shape = ClipPath(
      clipper: ChamferClipper.parallelogram(diagonal: diagonal),
      child: ColoredBox(
        color: fill ? color : Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: HoloType.monoFamily,
              fontSize: 11,
              letterSpacing: HoloType.ls2,
              fontWeight: FontWeight.w600,
              color: fill ? HoloColors.bg : color,
            ),
          ),
        ),
      ),
    );
    final bordered = fill
        ? shape
        : DecoratedBox(
            decoration: BoxDecoration(border: Border.all(color: color)),
            child: shape,
          );
    if (!glow) return bordered;
    return DecoratedBox(
      decoration: BoxDecoration(boxShadow: HoloGlow.of(color, intensity: 0.7)),
      child: bordered,
    );
  }
}

// Notched panels: the input-style TL+BR pattern from holo.jsx:157, the
// opposite TR+BL diagonal, all four corners, and a single TL chamfer.
class _NotchRow extends StatelessWidget {
  const _NotchRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: const [
        _NotchPanel(
          label: 'TL + BR (input)',
          clipper: ChamferClipper(topLeft: 8, bottomRight: 8),
        ),
        _NotchPanel(
          label: 'TR + BL',
          clipper: ChamferClipper(topRight: 8, bottomLeft: 8),
        ),
        _NotchPanel(
          label: 'all 4 (12px)',
          clipper: ChamferClipper(
            topLeft: 12,
            topRight: 12,
            bottomRight: 12,
            bottomLeft: 12,
          ),
        ),
        _NotchPanel(
          label: 'TL only (24)',
          clipper: ChamferClipper(topLeft: 24),
        ),
      ],
    );
  }
}

class _NotchPanel extends StatelessWidget {
  const _NotchPanel({required this.label, required this.clipper});

  final String label;
  final ChamferClipper clipper;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipPath(
            clipper: clipper,
            child: Container(
              height: 80,
              decoration: const BoxDecoration(
                color: HoloColors.glass,
                border: Border.fromBorderSide(
                  BorderSide(color: HoloColors.line2),
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                '${HoloGlyphs.diamondOutline} QUERY',
                style: TextStyle(
                  fontFamily: HoloType.monoFamily,
                  color: HoloColors.cyan,
                  fontSize: 11,
                  letterSpacing: HoloType.ls15,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: _captionStyle),
        ],
      ),
    );
  }
}

// Message bubbles: `me` clips top-left only, `them` clips bottom-right only.
class _MessageRow extends StatelessWidget {
  const _MessageRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      crossAxisAlignment: WrapCrossAlignment.start,
      children: [
        _Bubble(
          text: 'gimme a sec, joining',
          isMe: true,
        ),
        _Bubble(
          text: 'yeah, headset rebooting. 2min',
          isMe: false,
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.isMe});

  final String text;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      decoration: isMe
          ? BoxDecoration(
              boxShadow: HoloGlow.of(HoloColors.cyan, intensity: 0.4),
            )
          : null,
      child: ClipPath(
        clipper: isMe
            ? const ChamferClipper(topLeft: 10)
            : const ChamferClipper(bottomRight: 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isMe ? HoloColors.cyan : HoloColors.glass,
            border: isMe
                ? null
                : const Border.fromBorderSide(
                    BorderSide(color: HoloColors.line2),
                  ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Text(
              text,
              style: TextStyle(
                fontFamily: HoloType.bodyFamily,
                color: isMe ? HoloColors.bg : HoloColors.text,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Grid texture in isolation, plus the same grid at a smaller tile size so
// any seam at tile boundaries shows up.
class _GridRow extends StatelessWidget {
  const _GridRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: [
        _GridTile(
          label: 'default 60x52',
          painter: const HexGridPainter(
            color: Color.fromRGBO(94, 226, 255, 0.18),
          ),
        ),
        _GridTile(
          label: 'small 30x26',
          painter: const HexGridPainter(
            color: Color.fromRGBO(94, 226, 255, 0.18),
            tileWidth: 30,
            tileHeight: 26,
          ),
        ),
        _GridTile(
          label: 'magenta tint',
          painter: const HexGridPainter(
            color: Color.fromRGBO(255, 94, 213, 0.16),
          ),
        ),
      ],
    );
  }
}

class _GridTile extends StatelessWidget {
  const _GridTile({required this.label, required this.painter});

  final String label;
  final HexGridPainter painter;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 240,
          height: 140,
          decoration: const BoxDecoration(
            color: HoloColors.bg2,
            border: Border.fromBorderSide(BorderSide(color: HoloColors.line)),
          ),
          child: CustomPaint(painter: painter),
        ),
        const SizedBox(height: 6),
        Text(label, style: _captionStyle),
      ],
    );
  }
}

// Glow tiles across the cyan and magenta ramps so the (alpha, blur)
// curve on [HoloGlow.of] is visible at three points.
class _GlowRow extends StatelessWidget {
  const _GlowRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 24,
      runSpacing: 16,
      children: const [
        _GlowSwatch(color: HoloColors.cyan, intensity: 0.2, label: 'cyan 0.2'),
        _GlowSwatch(color: HoloColors.cyan, intensity: 0.6, label: 'cyan 0.6'),
        _GlowSwatch(color: HoloColors.cyan, intensity: 1.0, label: 'cyan 1.0'),
        _GlowSwatch(
          color: HoloColors.magenta,
          intensity: 0.2,
          label: 'mag 0.2',
        ),
        _GlowSwatch(
          color: HoloColors.magenta,
          intensity: 0.6,
          label: 'mag 0.6',
        ),
        _GlowSwatch(
          color: HoloColors.magenta,
          intensity: 1.0,
          label: 'mag 1.0',
        ),
      ],
    );
  }
}

class _GlowSwatch extends StatelessWidget {
  const _GlowSwatch({
    required this.color,
    required this.intensity,
    required this.label,
  });

  final Color color;
  final double intensity;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: color,
            boxShadow: HoloGlow.of(color, intensity: intensity),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: _captionStyle),
      ],
    );
  }
}

const _captionStyle = TextStyle(
  fontFamily: HoloType.monoFamily,
  color: HoloColors.faint,
  fontSize: 10,
  letterSpacing: HoloType.ls1,
);
