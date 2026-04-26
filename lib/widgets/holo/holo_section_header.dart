import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Per-group section header.
///
/// Mirrors the recurring `[diamond] [TITLE . count] [gradient line]`
/// row in `.design-source/recon-v2/project/variants/holo.jsx` (lines
/// 174 to 178, 351, 503). Used over every IMMERSED / ONLINE / AWAY /
/// OFFLINE bucket in the contacts pane.
///
/// [color] tints the rotated dot, the label, and the start of the
/// gradient line. The line tail fades to transparent so the next
/// section reads as separated without a hard divider rule.
class HoloSectionHeader extends StatelessWidget {
  const HoloSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.color = HoloColors.cyan,
  });

  final String title;
  final int? count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final label = count != null
        ? '$title  ${HoloGlyphs.bullet}  $count'
        : title;
    return Row(
      children: [
        Transform.rotate(
          angle: math.pi / 4,
          child: Container(width: 5, height: 5, color: color),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontFamily: HoloType.monoFamily,
            fontSize: 9,
            letterSpacing: HoloType.ls2,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withValues(alpha: 0.4), Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
