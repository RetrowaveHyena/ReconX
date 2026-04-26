import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Inline presence label.
///
/// Mirrors `HlStat` in `.design-source/recon-v2/project/variants/holo.jsx`
/// (lines 83 to 98). Renders a 4 logical-pixel rotated square in the
/// presence accent colour, followed by the all-caps mono label. The
/// glow on the dot only fires for [HoloPresence.immersed], matching the
/// `s === 'vr'` branch in the source.
class HoloStatusPill extends StatelessWidget {
  const HoloStatusPill({super.key, required this.presence});

  final HoloPresence presence;

  @override
  Widget build(BuildContext context) {
    final s = presence.style;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: math.pi / 4,
          child: Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: s.color,
              boxShadow: s.glow
                  ? [BoxShadow(color: s.color, blurRadius: 8)]
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          s.label,
          style: TextStyle(
            fontFamily: HoloType.monoFamily,
            fontSize: 9,
            letterSpacing: HoloType.ls15,
            color: s.color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
