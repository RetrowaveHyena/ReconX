import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:recon/clients/messaging_client.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/friends/friend_presence.dart';

/// Global Holo top-bar chrome.
///
/// Mirrors the desktop top hud bar at
/// `.design-source/recon-v2/project/variants/holo.jsx` lines 128 to 148.
/// Translucent navy fill, a faint cyan gradient hairline along the top,
/// `HoloColors.line` divider along the bottom. The left slot is the brand
/// lockup (hex tile + RECON wordmark + version chip); the right slot is
/// an optional presence cluster wired to [MessagingClient] when one is
/// in scope, followed by per-screen [actions].
///
/// Implements [PreferredSizeWidget] so it slots into [Scaffold.appBar]
/// directly. Scaffold reserves the status-bar inset on top of
/// [preferredSize] and we paint into that region so the cyan/magenta
/// background reads continuous with the [HoloBackground] underneath.
class HoloAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HoloAppBar({super.key, this.actions = const []});

  final List<Widget> actions;

  /// Bar height (excluding status bar inset). 64 gives the wordmark a
  /// generous vertical band so the brand reads as deliberate chrome
  /// rather than a logo dropped in the corner of an empty strip.
  static const double barHeight = 64;

  @override
  Size get preferredSize => const Size.fromHeight(barHeight);

  @override
  Widget build(BuildContext context) {
    // On a browser with no status bar there is no system inset and the
    // wordmark would otherwise crowd the top edge. Floor the inset at
    // 14 so the brand always has clear breathing room above. Real
    // status bars (>=20 on iOS, >=24 on Android) overrule the floor.
    final systemInset = MediaQuery.of(context).padding.top;
    final topInset = systemInset > 14 ? systemInset : 14.0;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color.fromRGBO(6, 8, 13, 0.5),
        border: Border(bottom: BorderSide(color: HoloColors.line)),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: SizedBox(
          height: barHeight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const _HoloBrand(),
                const Spacer(),
                const _PresenceCluster(),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Brand lockup: hex tile + RECON wordmark, vertically centred.
///
/// Flutter's default text layout pads each line with leading from the
/// font's ascent/descent metrics, even when `height: 1.0` is set. For
/// an all-caps wordmark with no descenders that shifts the visible
/// glyph below the line-box centre, which read as "bottom heavy"
/// against the hex tile. `TextHeightBehavior` with both
/// `applyHeightToFirstAscent` and `applyHeightToLastDescent` turned
/// off makes the glyph's cap-line and baseline coincide with the
/// box edges so the wordmark centres tightly against the hex.
class _HoloBrand extends StatelessWidget {
  const _HoloBrand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(
          width: 22,
          height: 22,
          child: ClipPath(
            clipper: HexClipper(),
            child: DecoratedBox(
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
        const SizedBox(width: 12),
        // SpaceGrotesk under canvaskit renders with more ascender
        // leading above the cap line than `TextHeightBehavior` flags
        // can fully suppress, so the wordmark visually sits ~3 px
        // below the hex's centre. Pin it inside a 22 px column
        // matching the hex and translate the glyph up by the residual
        // delta so the cap-line / baseline midpoint aligns to the
        // hex's vertical centre. Number is empirical, calibrated
        // against the mobile-portrait capture.
        SizedBox(
          height: 22,
          child: Transform.translate(
            offset: const Offset(0, -3),
            child: const Center(
              child: Text(
                'RECON',
                textHeightBehavior: TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
                style: TextStyle(
                  fontFamily: HoloType.displayFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: HoloType.ls4,
                  color: HoloColors.text,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Mono "v0.12.1-beta" label pinned to the bottom-left of the
/// authenticated shell.
///
/// Fetches the package version from [PackageInfo] once and caches it
/// statically across rebuilds; rebuilds during route changes do not
/// re-hit the platform channel. Renders nothing while the version is
/// still loading so the corner stays clean during boot.
class HoloVersionLabel extends StatefulWidget {
  const HoloVersionLabel({super.key});

  @override
  State<HoloVersionLabel> createState() => _HoloVersionLabelState();
}

class _HoloVersionLabelState extends State<HoloVersionLabel> {
  static String? _cachedVersion;

  @override
  void initState() {
    super.initState();
    if (_cachedVersion != null) return;
    unawaited(
      PackageInfo.fromPlatform().then((info) {
        if (!mounted) return;
        setState(() {
          _cachedVersion = info.version;
        });
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cachedVersion == null) return const SizedBox.shrink();
    return Text(
      'v${_cachedVersion!}',
      style: const TextStyle(
        fontFamily: HoloType.monoFamily,
        fontSize: 10,
        color: HoloColors.faint,
        letterSpacing: HoloType.ls1,
      ),
    );
  }
}

/// Right-aligned presence cluster: connection indicator + immersed friend
/// count. Renders nothing when no [MessagingClient] is available (e.g.
/// the login screen) so screens outside the authenticated shell stay
/// uncluttered. The "IMMERSED" count is sourced from
/// [isImmersed] in `widgets/friends/friend_presence.dart`, the single
/// owner of the VR-bucket rule.
class _PresenceCluster extends StatelessWidget {
  const _PresenceCluster();

  @override
  Widget build(BuildContext context) {
    final mClient = context.watch<MessagingClient?>();
    if (mClient == null) return const SizedBox.shrink();
    final immersed = mClient.cachedFriends.where(isImmersed).length;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '${HoloGlyphs.circle} CLOUDX',
            style: TextStyle(
              fontFamily: HoloType.monoFamily,
              fontSize: 10,
              color: HoloColors.green,
              letterSpacing: HoloType.ls1,
            ),
          ),
          if (immersed > 0) ...[
            const SizedBox(width: 12),
            Text(
              '${HoloGlyphs.diamondFilled} $immersed',
              style: const TextStyle(
                fontFamily: HoloType.monoFamily,
                fontSize: 10,
                color: HoloColors.cyan,
                letterSpacing: HoloType.ls1,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
