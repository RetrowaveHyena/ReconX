import 'dart:async';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:recon/clients/messaging_client.dart';
import 'package:recon/models/users/friend.dart';
import 'package:recon/models/users/online_status.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';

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

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color.fromRGBO(6, 8, 13, 0.5),
        border: Border(bottom: BorderSide(color: HoloColors.line)),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: SizedBox(
          height: kToolbarHeight,
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 1,
                child: _CyanHairline(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const _HoloBrand(),
                    const Spacer(),
                    const _PresenceCluster(),
                    ...actions,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Faint cyan gradient line drawn at the top edge of [HoloAppBar].
///
/// Mirrors `holo.jsx:125`, a 1px gradient `transparent -> cyan -> transparent`
/// at 0.4 opacity that sits across the top of the screen above the hud bar.
class _CyanHairline extends StatelessWidget {
  const _CyanHairline();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            Color.fromRGBO(94, 226, 255, 0.4),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

/// Brand lockup: hex tile + RECON wordmark + version chip.
///
/// The version is fetched from [PackageInfo] once on first mount and
/// cached statically across rebuilds; the per-screen app bar swap on
/// tab change rebuilds this widget every time so the cache avoids
/// re-hitting the platform channel for the same constant value.
class _HoloBrand extends StatefulWidget {
  const _HoloBrand();

  @override
  State<_HoloBrand> createState() => _HoloBrandState();
}

class _HoloBrandState extends State<_HoloBrand> {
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
    return Row(
      mainAxisSize: MainAxisSize.min,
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
        const SizedBox(width: 10),
        const Text(
          'RECON',
          style: TextStyle(
            fontFamily: HoloType.displayFamily,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: HoloType.ls4,
            color: HoloColors.text,
          ),
        ),
        if (_cachedVersion != null) ...[
          const SizedBox(width: 8),
          Text(
            'v${_cachedVersion!}',
            style: const TextStyle(
              fontFamily: HoloType.monoFamily,
              fontSize: 10,
              color: HoloColors.cyan,
            ),
          ),
        ],
      ],
    );
  }
}

/// Right-aligned presence cluster: connection indicator + immersed friend
/// count. Renders nothing when no [MessagingClient] is available (e.g.
/// the login screen) so screens outside the authenticated shell stay
/// uncluttered.
///
/// "IMMERSED" is the count of non-headless, non-bot, non-offline friends
/// whose `outputDevice` reads as a VR/standalone headset. Anything else
/// (Screen, Unknown, ...) is treated as a desktop user and not counted.
class _PresenceCluster extends StatelessWidget {
  const _PresenceCluster();

  @override
  Widget build(BuildContext context) {
    final mClient = context.watch<MessagingClient?>();
    if (mClient == null) return const SizedBox.shrink();
    final immersed = mClient.cachedFriends.where(_isImmersed).length;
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

  static bool _isImmersed(Friend f) {
    final status = f.userStatus;
    if (f.isHeadless || f.isBot) return false;
    if (status.onlineStatus == OnlineStatus.offline ||
        status.onlineStatus == OnlineStatus.invisible) {
      return false;
    }
    final device = status.outputDevice.toLowerCase();
    return device == 'headset' || device == 'standalone' || device == 'vr';
  }
}
