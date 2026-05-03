import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:recon/models/users/friend.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/friends/friend_presence.dart';

/// Inline presence dot for a [Friend].
///
/// Rotated 4 logical-pixel square in the bucket accent colour, matching
/// the dot half of `HoloStatusPill` (and the section-header diamond at
/// holo.jsx:175). The IMMERSED bucket glows; the others render flat.
/// Used by [MessagesList]'s session header in the redesigned shell.
class FriendOnlineStatusIndicator extends StatelessWidget {
  const FriendOnlineStatusIndicator({required this.friend, super.key});

  final Friend friend;

  @override
  Widget build(BuildContext context) {
    final s = holoPresenceOf(friend).style;
    return Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: 4,
        height: 4,
        decoration: BoxDecoration(
          color: s.color,
          boxShadow: s.glow ? [BoxShadow(color: s.color, blurRadius: 8)] : null,
        ),
      ),
    );
  }
}
