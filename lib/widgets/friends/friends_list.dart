import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recon/clients/messaging_client.dart';
import 'package:recon/models/users/friend.dart';
import 'package:recon/models/users/user.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/default_error_widget.dart';
import 'package:recon/widgets/friends/friend_list_tile.dart';
import 'package:recon/widgets/friends/friend_presence.dart';
import 'package:recon/widgets/holo/holo_field.dart';
import 'package:recon/widgets/holo/holo_panel.dart';
import 'package:recon/widgets/holo/holo_section_header.dart';

/// Holo "CHAT" tab body.
///
/// Mirrors the contacts pane at `.design-source/recon-v2/project/variants
/// /holo.jsx` lines 152 to 202 (mobile variant at 502 to 562). Top header
/// with the contacts count, inline search, optional magenta requests
/// banner, then a sectioned list (IMMERSED / ONLINE / AWAY / OFFLINE)
/// over real `MessagingClient` data. Pull-to-refresh re-fetches the
/// status snapshot the same way the legacy list did.
///
/// The list is the only screen widget; the global Holo top bar is
/// supplied by [FriendsListAppBar] from `homepage.dart`.
class FriendsList extends StatefulWidget {
  const FriendsList({super.key});

  @override
  State<FriendsList> createState() => _FriendsListState();
}

class _FriendsListState extends State<FriendsList>
    with AutomaticKeepAliveClientMixin {
  String _searchFilter = '';
  bool _showOffline = false;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Consumer<MessagingClient>(
      builder: (context, mClient, _) {
        if (mClient.initStatus == null) {
          return const _LoadingHairline();
        }
        if (mClient.initStatus!.isNotEmpty) {
          return DefaultErrorWidget(
            message: mClient.initStatus,
            onRetry: () async {
              mClient.resetInitStatus();
              await mClient.refreshFriendsListWithErrorHandler();
            },
          );
        }
        final filtered = _filtered(mClient.cachedFriends);
        return FriendsListBody(
          friends: filtered,
          requests: mClient.cachedFriendRequests,
          selectedId: mClient.selectedFriend?.contactUserId,
          unreadsFor: {
            for (final f in filtered)
              f.contactUserId: mClient.getUnreadsForFriend(f).length,
          },
          searchFilter: _searchFilter,
          showOffline: _showOffline,
          onSearchChanged: (v) => setState(() => _searchFilter = v),
          onShowOffline: () => setState(() => _showOffline = true),
          onRefresh: () async {
            mClient.resetInitStatus();
            await mClient.refreshFriendsListWithErrorHandler();
            await Future<void>.delayed(const Duration(seconds: 2));
          },
          onRequestsTap: () => _openRequestsDialog(context, mClient),
        );
      },
    );
  }

  Future<void> _openRequestsDialog(
    BuildContext context,
    MessagingClient mClient,
  ) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (_) => _RequestsDialog(
        client: mClient,
        requests: mClient.cachedFriendRequests,
      ),
    );
  }

  List<Friend> _filtered(List<Friend> friends) {
    if (_searchFilter.isEmpty) return friends;
    final needle = _searchFilter.toLowerCase();
    return friends
        .where((f) => f.contactUsername.toLowerCase().contains(needle))
        .toList()
      ..sort(
        (a, b) => a.contactUsername.length.compareTo(b.contactUsername.length),
      );
  }

  @override
  bool get wantKeepAlive => true;
}

/// One-pixel cyan hairline that doubles as a quiet loading state. The
/// regular Material progress indicator clashes hard with the Holo
/// palette; a faint horizontal pulse reads as "still booting" without
/// dropping the design language.
class _LoadingHairline extends StatelessWidget {
  const _LoadingHairline();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: 2,
        child: LinearProgressIndicator(
          backgroundColor: Colors.transparent,
          color: HoloColors.cyan,
          minHeight: 2,
        ),
      ),
    );
  }
}

/// Stateless render layer for the contacts pane. Holds no provider
/// dependency so the dev preview can drive it with mock data.
class FriendsListBody extends StatelessWidget {
  const FriendsListBody({
    super.key,
    required this.friends,
    required this.requests,
    required this.unreadsFor,
    required this.selectedId,
    required this.searchFilter,
    required this.showOffline,
    required this.onSearchChanged,
    required this.onShowOffline,
    required this.onRefresh,
    required this.onRequestsTap,
  });

  final List<Friend> friends;
  final List<Friend> requests;

  /// Per-friend unread message count, keyed by `contactUserId`. Missing
  /// keys are treated as 0.
  final Map<String, int> unreadsFor;

  /// `contactUserId` of the currently-open DM thread, or null. Drives
  /// the cyan-tint highlight on the active row.
  final String? selectedId;

  final String searchFilter;
  final bool showOffline;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onShowOffline;
  final Future<void> Function() onRefresh;
  final VoidCallback onRequestsTap;

  @override
  Widget build(BuildContext context) {
    final immersed = friends
        .where((f) => holoPresenceOf(f) == HoloPresence.immersed)
        .toList();
    final online =
        friends.where((f) => holoPresenceOf(f) == HoloPresence.online).toList();
    final away =
        friends.where((f) => holoPresenceOf(f) == HoloPresence.away).toList();
    final offline = friends
        .where((f) => holoPresenceOf(f) == HoloPresence.offline)
        .toList();
    // Homepage sets extendBodyBehindAppBar / extendBody so the body
    // gradient paints continuous behind the chrome. The Scaffold already
    // bakes the AppBar height into MediaQuery.padding.top here; adding
    // kToolbarHeight again would double-count and leave a giant dead
    // gap above the header. Same shape for the bottom nav.
    final media = MediaQuery.of(context);
    final topInset = media.padding.top + 16;
    final bottomInset = media.padding.bottom + 24;

    // The contacts pane is dense single-column content. Stretching it
    // across a 1280+ desktop viewport leaves the row chrome 800+ px
    // wider than the content it contains and breaks the connection
    // between name and unread badge. Cap the readable column at a
    // tablet-friendly width and centre it; the Holo gradient continues
    // to fill the screen behind it.
    const double maxColumnWidth = 560;

    return RefreshIndicator(
      onRefresh: onRefresh,
      backgroundColor: HoloColors.bg2,
      color: HoloColors.cyan,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxColumnWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
            children: [
              if (requests.isNotEmpty) ...[
                _RequestsBanner(requests: requests, onTap: onRequestsTap),
                const SizedBox(height: 14),
              ],
              _Header(total: friends.length, immersed: immersed.length),
              const SizedBox(height: 12),
              HoloField(
                hintText:
                    '${HoloGlyphs.diamondOutline}  Search contacts, sessions, tags',
                onChanged: onSearchChanged,
              ),
              const SizedBox(height: 14),
              if (immersed.isNotEmpty)
                _Group(
                  presence: HoloPresence.immersed,
                  friends: immersed,
                  unreadsFor: unreadsFor,
                  selectedId: selectedId,
                ),
              if (online.isNotEmpty)
                _Group(
                  presence: HoloPresence.online,
                  friends: online,
                  unreadsFor: unreadsFor,
                  selectedId: selectedId,
                ),
              if (away.isNotEmpty)
                _Group(
                  presence: HoloPresence.away,
                  friends: away,
                  unreadsFor: unreadsFor,
                  selectedId: selectedId,
                ),
              if (offline.isNotEmpty)
                showOffline || searchFilter.isNotEmpty
                    ? _Group(
                        presence: HoloPresence.offline,
                        friends: offline,
                        unreadsFor: unreadsFor,
                        selectedId: selectedId,
                      )
                    : _OfflineCollapsed(
                        count: offline.length,
                        onShow: onShowOffline,
                      ),
              if (friends.isEmpty && searchFilter.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'NO MATCH',
                      style: TextStyle(
                        fontFamily: HoloType.monoFamily,
                        fontSize: 10,
                        letterSpacing: HoloType.ls3,
                        color: HoloColors.faint,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Title row: 'Contacts' display + right-aligned mono count. The
/// `IMMERSED` suffix elides when nobody is in-headset to keep the
/// row from reading as if it always had two stats.
class _Header extends StatelessWidget {
  const _Header({required this.total, required this.immersed});

  final int total;
  final int immersed;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text(
          'Contacts',
          style: TextStyle(
            fontFamily: HoloType.displayFamily,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: HoloType.ls1,
            color: HoloColors.text,
          ),
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(
            immersed > 0
                ? '$total ${HoloGlyphs.bullet} $immersed IMMERSED'
                : '$total',
            style: const TextStyle(
              fontFamily: HoloType.monoFamily,
              fontSize: 10,
              color: HoloColors.dim,
              letterSpacing: HoloType.ls1,
            ),
          ),
        ),
      ],
    );
  }
}

/// Magenta-bordered glass panel. Renders the count + truncated requester
/// names; the tap target is the whole panel, opening a small dialog with
/// per-contact accept / decline rows.
class _RequestsBanner extends StatelessWidget {
  const _RequestsBanner({required this.requests, required this.onTap});

  final List<Friend> requests;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final names =
        requests.map((f) => f.contactUsername).join(' ${HoloGlyphs.bullet} ');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: HoloPanel(
        accent: HoloColors.magenta,
        color: const Color.fromRGBO(255, 94, 213, 0.04),
        chamfer: const HoloChamfer.opposite(size: 10),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${HoloGlyphs.diamondFilled} ${requests.length} '
                  '${requests.length == 1 ? 'INCOMING REQUEST' : 'INCOMING REQUESTS'}',
                  style: const TextStyle(
                    fontFamily: HoloType.monoFamily,
                    fontSize: 9,
                    letterSpacing: HoloType.ls2,
                    color: HoloColors.magenta,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  'VIEW ${HoloGlyphs.triangleRight}',
                  style: TextStyle(
                    fontFamily: HoloType.monoFamily,
                    fontSize: 9,
                    letterSpacing: HoloType.ls15,
                    color: HoloColors.magenta,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              names,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: HoloType.bodyFamily,
                fontSize: 12,
                color: HoloColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestsDialog extends StatelessWidget {
  const _RequestsDialog({required this.client, required this.requests});

  final MessagingClient client;
  final List<Friend> requests;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: HoloPanel(
        accent: HoloColors.magenta,
        color: HoloColors.bg2,
        chamfer: const HoloChamfer.all(size: 12),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${HoloGlyphs.diamondFilled} INCOMING REQUESTS',
              style: const TextStyle(
                fontFamily: HoloType.monoFamily,
                fontSize: 10,
                letterSpacing: HoloType.ls25,
                color: HoloColors.magenta,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            for (final f in requests) ...[
              _RequestRow(friend: f, client: client),
              if (f != requests.last) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _RequestRow extends StatefulWidget {
  const _RequestRow({required this.friend, required this.client});

  final Friend friend;
  final MessagingClient client;

  @override
  State<_RequestRow> createState() => _RequestRowState();
}

class _RequestRowState extends State<_RequestRow> {
  bool _busy = false;
  String? _resolved;

  @override
  Widget build(BuildContext context) {
    if (_resolved != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          '${widget.friend.contactUsername} ${HoloGlyphs.bullet} $_resolved',
          style: const TextStyle(
            fontFamily: HoloType.monoFamily,
            fontSize: 10,
            color: HoloColors.faint,
            letterSpacing: HoloType.ls1,
          ),
        ),
      );
    }
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.friend.contactUsername,
            style: const TextStyle(
              fontFamily: HoloType.bodyFamily,
              fontSize: 14,
              color: HoloColors.text,
            ),
          ),
        ),
        if (_busy)
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: HoloColors.cyan,
            ),
          )
        else ...[
          _MiniChip(
            label: 'ACCEPT',
            color: HoloColors.cyan,
            onTap: () => _act(true),
          ),
          const SizedBox(width: 6),
          _MiniChip(
            label: 'DECLINE',
            color: HoloColors.faint,
            onTap: () => _act(false),
          ),
        ],
      ],
    );
  }

  Future<void> _act(bool accept) async {
    setState(() => _busy = true);
    try {
      final ok = accept
          ? await widget.client.addContact(
              _userFromFriend(widget.friend),
            )
          : await widget.client.removeContact(widget.friend);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _resolved = ok ? (accept ? 'accepted' : 'declined') : 'failed';
      });
    } catch (e, s) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _resolved = 'failed';
      });
    }
  }
}

/// Small filled mono pill, sized to fit two on a single dialog row.
class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(border: Border.all(color: color)),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: HoloType.monoFamily,
            fontSize: 10,
            letterSpacing: HoloType.ls15,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ),
    );
  }
}

/// Header + per-friend tile column for one presence bucket.
class _Group extends StatelessWidget {
  const _Group({
    required this.presence,
    required this.friends,
    required this.unreadsFor,
    required this.selectedId,
  });

  final HoloPresence presence;
  final List<Friend> friends;
  final Map<String, int> unreadsFor;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final s = presence.style;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: HoloSectionHeader(
              title: s.label,
              count: friends.length,
              color: s.color,
            ),
          ),
          for (final f in friends)
            FriendListTile(
              key: ValueKey(f.contactUserId),
              friend: f,
              unreads: unreadsFor[f.contactUserId] ?? 0,
              selected: f.contactUserId == selectedId,
            ),
        ],
      ),
    );
  }
}

/// Collapsed OFFLINE bucket. One mono row that promotes to a full
/// section on tap, mirroring the "show N" affordance from the spec.
class _OfflineCollapsed extends StatelessWidget {
  const _OfflineCollapsed({required this.count, required this.onShow});

  final int count;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onShow,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: HoloSectionHeader(
                title: 'OFFLINE  ${HoloGlyphs.bullet}  $count',
                color: HoloColors.faint,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'SHOW',
              style: TextStyle(
                fontFamily: HoloType.monoFamily,
                fontSize: 9,
                letterSpacing: HoloType.ls15,
                color: HoloColors.dim,
              ),
            ),
            const SizedBox(width: 4),
            const Text(
              HoloGlyphs.triangleRight,
              style: TextStyle(
                fontFamily: HoloType.monoFamily,
                fontSize: 9,
                color: HoloColors.dim,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// `addContact` takes a `User`; the request friend already carries the
// id and username, the rest is filler the client doesn't read.
User _userFromFriend(Friend f) => User(
      id: f.contactUserId,
      username: f.contactUsername,
      registrationDate: DateTime.fromMillisecondsSinceEpoch(0),
    );
