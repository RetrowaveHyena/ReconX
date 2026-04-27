import 'package:flutter/material.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Chamfered Holo on/off switch.
///
/// Drop-in replacement for Material [Switch] inside Holo surfaces.
/// 32x18 track with a 4px chamfer, [HoloColors.line2] outline, and a
/// 12x12 thumb that slides between the two ends. The thumb picks up the
/// cyan accent + glow halo when [value] is true and the dim faint colour
/// when false; the track tints faintly cyan in the on state to make the
/// state read at a glance from across a settings list.
///
/// The shape mirrors the chamfered checkbox glyph from the login screen
/// (login_screen.dart `_PersistCheckbox`); kept as its own primitive so
/// settings rows can compose it directly without re-deriving the chamfer
/// strokes per row.
class HoloToggle extends StatelessWidget {
  const HoloToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  static const ChamferClipper _clipper = ChamferClipper(
    topLeft: 4,
    bottomRight: 4,
  );

  @override
  Widget build(BuildContext context) {
    final thumbColor = value ? HoloColors.cyan : HoloColors.dim;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: 32,
        height: 18,
        child: ClipPath(
          clipper: _clipper,
          child: CustomPaint(
            foregroundPainter: const ChamferStrokePainter(
              clipper: _clipper,
              color: HoloColors.line2,
              strokeWidth: 2,
            ),
            child: ColoredBox(
              color: value
                  ? HoloColors.cyan.withValues(alpha: 0.12)
                  : Colors.transparent,
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 140),
                curve: Curves.easeOut,
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: thumbColor,
                      boxShadow: value
                          ? HoloGlow.of(HoloColors.cyan, intensity: 0.4)
                          : null,
                    ),
                    child: const SizedBox(width: 12, height: 12),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
