import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recon/auxiliary.dart';
import 'package:recon/clients/messaging_client.dart';
import 'package:recon/models/message.dart';
import 'package:recon/models/users/friend.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/friends/friend_presence.dart';
import 'package:recon/widgets/holo/holo_avatar.dart';
import 'package:recon/widgets/messages/messages_list.dart';

/// Single contact row in the Holo friends list.
///
/// Layout: avatar, then the title block (name + last-contacted timestamp
/// inline, session subtitle below), then the unread badge alone on the
/// right edge centred against the row. The active row gets a cyan-tint
/// fill plus a 2px cyan left border. Tapping opens the DM thread, marks
/// unreads read, and clears [MessagingClient.selectedFriend] on pop.
class FriendListTile extends StatelessWidget {
  const FriendListTile({
    required this.friend,
    required this.unreads,
    this.selected = false,
    super.key,
  });

  final Friend friend;
  final int unreads;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final imageUri = Aux.resdbToHttp(friend.userProfile.iconUrl);
    final session = friend.userStatus.currentSessionIndex == -1
        ? null
        : friend.userStatus.decodedSessions
            .elementAtOrNull(friend.userStatus.currentSessionIndex);
    // formattedName.toString() strips Resonite's inline colour tags so
    // the mono dim subtitle stays readable. Falls back to .name for
    // mocked sessions where the FormatNode hasn't been built yet.
    final sessionLabel = session == null
        ? null
        : (session.formattedName.toString().isEmpty
            ? session.name
            : session.formattedName.toString());
    final subtitle = _subtitle(friend, sessionLabel);
    final hue = (friend.contactUserId.hashCode % 360).abs().toDouble();
    final immersed = isImmersed(friend);
    final ago = _ago(friend.latestMessageTime);

    // Reserve a fixed-width right rail so rows with and without a badge
    // share the same content width: the timestamp inside the title row
    // never wanders, and the badge slot stays consistent across rows.
    const double rightRailWidth = 32;

    return InkWell(
      onTap: () => _open(context),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? const Color.fromRGBO(94, 226, 255, 0.06) : null,
          border: Border(
            left: BorderSide(
              color: selected ? HoloColors.cyan : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // The avatar's VR ring inset (-2 each side) makes the
              // widget paint into a 36 px box for a 32 px hex. Pin a
              // fixed slot so VR and non-VR rows align horizontally
              // and the avatar centres against its column.
              SizedBox(
                width: 36,
                child: Center(
                  child: HoloAvatar(
                    label: friend.contactUsername,
                    hue: hue,
                    size: 32,
                    vr: immersed,
                    imageProvider:
                        imageUri.isEmpty ? null : NetworkImage(imageUri),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            friend.contactUsername,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: HoloType.bodyFamily,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: HoloColors.text,
                            ),
                          ),
                        ),
                        if (ago.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            ago,
                            style: const TextStyle(
                              fontFamily: HoloType.monoFamily,
                              fontSize: 10,
                              color: HoloColors.faint,
                            ),
                          ),
                        ],
                        if (friend.isHeadless) ...[
                          const SizedBox(width: 8),
                          const _Tag(label: 'HOST'),
                        ] else if (friend.isBot) ...[
                          const SizedBox(width: 8),
                          const _Tag(label: 'BOT'),
                        ],
                      ],
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: HoloType.monoFamily,
                          fontSize: 10,
                          color: HoloColors.dim,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: rightRailWidth,
                child: Center(
                  child:
                      unreads > 0 ? _UnreadBadge(unreads: unreads) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _subtitle(Friend friend, String? sessionName) {
    if (friend.isOffline) return null;
    if (sessionName != null && sessionName.isNotEmpty) {
      return '${HoloGlyphs.triangleRight} $sessionName';
    }
    if (friend.isHeadless) return '${HoloGlyphs.triangleRight} HEADLESS HOST';
    return null;
  }

  Future<void> _open(BuildContext context) async {
    final mClient = Provider.of<MessagingClient>(context, listen: false);
    unawaited(
      Future(() async {
        await mClient.loadUserMessageCache(friend.contactUserId);
        final pending = mClient.getUnreadsForFriend(friend);
        if (pending.isNotEmpty) {
          mClient.markMessagesRead(
            MarkReadBatch(
              senderId: friend.contactUserId,
              ids: pending.map((e) => e.id).toList(),
              readTime: DateTime.now(),
            ),
          );
        }
      }),
    );
    mClient.selectedFriend = friend;
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChangeNotifierProvider<MessagingClient>.value(
          value: mClient,
          child: const MessagesList(),
        ),
      ),
    );
    mClient.selectedFriend = null;
  }
}

/// Amber outlined mono pill used inline next to a contact's name. The
/// design source uses this slot for DEV / OFC / other community badges
/// (holo.jsx:189); ReCon doesn't track those yet, so today this only
/// renders for headless hosts and bot accounts.
class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        border: Border.all(
          color: HoloColors.amber.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: HoloType.monoFamily,
          fontSize: 8,
          letterSpacing: HoloType.ls1,
          color: HoloColors.amber,
        ),
      ),
    );
  }
}

/// Cyan unread-count badge. Filled with a soft halo so it reads at a
/// glance against the dim row chrome.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.unreads});

  final int unreads;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: HoloGlow.of(HoloColors.cyan, intensity: 0.6),
      ),
      child: Container(
        constraints: const BoxConstraints(minWidth: 18),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        color: HoloColors.cyan,
        alignment: Alignment.center,
        child: Text(
          '$unreads',
          style: const TextStyle(
            fontFamily: HoloType.monoFamily,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: HoloColors.bg,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

/// Compact "time since" label for the row title, mirroring the desktop
/// hud's mono timestamp pattern. Empty when [t] is the epoch sentinel
/// (Friend.empty / never-messaged contacts) so the row title doesn't
/// trail a meaningless "55y" chip.
String _ago(DateTime t) {
  final epoch = t.millisecondsSinceEpoch;
  if (epoch == 0) return '';
  final diff = DateTime.now().difference(t);
  if (diff.isNegative) return 'now';
  if (diff.inMinutes < 1) return 'now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m';
  if (diff.inHours < 24) return '${diff.inHours}h';
  if (diff.inDays < 7) return '${diff.inDays}d';
  if (diff.inDays < 365) return '${(diff.inDays / 7).floor()}w';
  return '${(diff.inDays / 365).floor()}y';
}
