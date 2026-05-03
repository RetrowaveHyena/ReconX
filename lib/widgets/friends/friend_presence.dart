import 'package:recon/models/users/friend.dart';
import 'package:recon/models/users/online_status.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Friend / Resonite-presence -> Holo bucket mapping.
///
/// The contacts pane in `.design-source/recon-v2/project/variants/holo.jsx`
/// (lines 169 to 172) collapses Resonite's six-state online enum into four
/// visual buckets: IMMERSED, ONLINE, AWAY, OFFLINE. This file is the single
/// place that makes that decision; the section list, the row avatar's `vr`
/// flag, and the app-bar immersed counter all read from here.
///
/// Headless hosts are surfaced as ONLINE (the row carries a HEADLESS tag
/// instead) so an empty-but-running world still reads as reachable. Bots
/// follow the same rule. A user reading as offline or invisible always
/// lands in OFFLINE regardless of `outputDevice`.

/// True when the user is currently in a Resonite session on a VR or
/// standalone headset. Anything else (Screen, Unknown, ...) is treated as
/// a desktop user.
bool isImmersed(Friend f) {
  if (f.isHeadless || f.isBot || f.isOffline) return false;
  final device = f.userStatus.outputDevice.toLowerCase();
  return device == 'headset' || device == 'standalone' || device == 'vr';
}

/// Holo presence bucket for [f]. Drives both the IMMERSED / ONLINE / AWAY
/// / OFFLINE section grouping and the `vr` flag on the row avatar.
HoloPresence holoPresenceOf(Friend f) {
  if (f.isOffline) return HoloPresence.offline;
  if (isImmersed(f)) return HoloPresence.immersed;
  switch (f.userStatus.onlineStatus) {
    case OnlineStatus.away:
    case OnlineStatus.busy:
      return HoloPresence.away;
    case OnlineStatus.offline:
    case OnlineStatus.invisible:
      return HoloPresence.offline;
    case OnlineStatus.online:
    case OnlineStatus.sociable:
      return HoloPresence.online;
  }
}
