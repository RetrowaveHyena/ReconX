import 'package:flutter/material.dart';
import 'package:recon/models/session.dart';
import 'package:recon/models/users/friend.dart';
import 'package:recon/models/users/friend_status.dart';
import 'package:recon/models/users/online_status.dart';
import 'package:recon/models/users/user_profile.dart';
import 'package:recon/models/users/user_status.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/widgets/friends/friends_list.dart';
import 'package:recon/widgets/holo/holo_app_bar.dart';

/// Headless preview for the redesigned contacts pane (CHAT tab body).
///
/// Drives [FriendsListBody] with a fixed roster covering every presence
/// bucket and a non-empty incoming-requests banner so a single capture
/// exercises every visual surface in the spec.
///
/// Boot via the alt entry at `lib/main_friends_list_preview.dart`.
class FriendsListPreview extends StatefulWidget {
  const FriendsListPreview({super.key});

  @override
  State<FriendsListPreview> createState() => _FriendsListPreviewState();
}

class _FriendsListPreviewState extends State<FriendsListPreview> {
  String _query = '';
  bool _showOffline = false;

  @override
  Widget build(BuildContext context) {
    final all = _mockRoster();
    final needle = _query.toLowerCase();
    final filtered = _query.isEmpty
        ? all
        : (all
            .where((f) => f.contactUsername.toLowerCase().contains(needle))
            .toList()
          ..sort(
            (a, b) =>
                a.contactUsername.length.compareTo(b.contactUsername.length),
          ));
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: const HoloAppBar(),
      body: HoloBackground(
        child: Stack(
          children: [
            FriendsListBody(
              friends: filtered,
              requests: _mockRequests(),
              unreadsFor: const {
                'mock-medra': 2,
                'mock-paperthin': 1,
              },
              selectedId: 'mock-medra',
              searchFilter: _query,
              showOffline: _showOffline,
              onSearchChanged: (v) => setState(() => _query = v),
              onShowOffline: () => setState(() => _showOffline = true),
              onRefresh: () async {},
              onRequestsTap: () {},
            ),
            const Positioned(
              left: 18,
              bottom: 14,
              child: HoloVersionLabel(),
            ),
          ],
        ),
      ),
    );
  }
}

List<Friend> _mockRoster() => [
      _friend(
        id: 'mock-medra',
        username: 'Medra',
        status: OnlineStatus.online,
        device: 'Headset',
        sessionName: 'Cloud Garden',
        ago: const Duration(minutes: 1),
      ),
      _friend(
        id: 'mock-rampa',
        username: 'rampa_3d',
        status: OnlineStatus.sociable,
        device: 'Headset',
        sessionName: 'Particle Lab',
        ago: const Duration(minutes: 14),
      ),
      _friend(
        id: 'mock-eske',
        username: 'eske',
        status: OnlineStatus.online,
        device: 'Standalone',
        sessionName: 'Avatar Hub',
        ago: const Duration(minutes: 32),
      ),
      _friend(
        id: 'mock-nutcake',
        username: 'Nutcake',
        status: OnlineStatus.online,
        device: 'Screen',
        sessionName: 'Devhall',
        ago: const Duration(hours: 1),
      ),
      _friend(
        id: 'mock-paperthin',
        username: 'paperthin',
        status: OnlineStatus.sociable,
        device: 'Screen',
        ago: const Duration(hours: 3),
      ),
      _friend(
        id: 'mock-rin',
        username: 'rin.exe',
        status: OnlineStatus.away,
        device: 'Screen',
        sessionName: 'idle / The Library',
        ago: const Duration(hours: 5),
      ),
      _friend(
        id: 'mock-mothbeam',
        username: 'mothbeam',
        status: OnlineStatus.busy,
        device: 'Headset',
        sessionName: 'Recording Stage',
        ago: const Duration(hours: 9),
      ),
      _friend(
        id: 'mock-cloudhost',
        username: 'cloud_host_42',
        status: OnlineStatus.online,
        device: 'Unknown',
        sessionType: UserSessionType.headless,
        sessionName: 'CON Public Lobby',
        ago: const Duration(hours: 2),
      ),
      _friend(
        id: 'mock-cyro',
        username: 'Cyro',
        status: OnlineStatus.offline,
        device: 'Unknown',
        ago: const Duration(days: 1),
      ),
      _friend(
        id: 'mock-j4',
        username: 'J4',
        status: OnlineStatus.offline,
        device: 'Unknown',
        ago: const Duration(days: 4),
      ),
      _friend(
        id: 'mock-feros',
        username: 'feros.iridium',
        status: OnlineStatus.invisible,
        device: 'Unknown',
        ago: const Duration(days: 12),
      ),
    ];

List<Friend> _mockRequests() => [
      _friend(
        id: 'mock-kira',
        username: 'kira_aurora',
        status: OnlineStatus.online,
        device: 'Headset',
        ago: const Duration(minutes: 4),
        accepted: false,
      ),
      _friend(
        id: 'mock-ferro',
        username: 'ferrofluid',
        status: OnlineStatus.offline,
        device: 'Unknown',
        ago: const Duration(hours: 2),
        accepted: false,
      ),
    ];

Friend _friend({
  required String id,
  required String username,
  required OnlineStatus status,
  required String device,
  required Duration ago,
  String? sessionName,
  UserSessionType sessionType = UserSessionType.graphicalClient,
  bool accepted = true,
}) {
  final time = DateTime.now().subtract(ago);
  return Friend(
    contactUserId: id,
    contactUsername: username,
    ownerId: id,
    userStatus: UserStatus.empty().copyWith(
      onlineStatus: status,
      outputDevice: device,
      sessionType: sessionType,
      lastStatusChange: time,
      currentSessionIndex: sessionName == null ? -1 : 0,
      isPresent:
          status != OnlineStatus.offline && status != OnlineStatus.invisible,
      decodedSessions: sessionName == null ? const [] : [_session(sessionName)],
    ),
    userProfile: UserProfile.empty(),
    contactStatus: ContactStatus.accepted,
    latestMessageTime: time,
    isAccepted: accepted,
  );
}

Session _session(String name) {
  return Session(
    name: name,
    description: '',
    tags: const [],
    id: 'mock-session',
    hostUserId: '',
    hostMachineId: '',
    hostUsername: '',
    universeId: '',
    appVersion: '',
    headlessHost: false,
    sessionURLs: const [],
    sessionUsers: const [],
    thumbnailUrl: '',
    joinedUsers: 0,
    minActiveUsers: 0,
    totalJoinedUsers: 0,
    totalActiveUsers: 0,
    maxUsers: 16,
    mobileFriendly: false,
    sessionBeginTime: DateTime.now(),
    lastUpdate: DateTime.now(),
    accessLevel: SessionAccessLevel.contacts,
    hideFromListing: false,
    broadcastKey: '',
    awayKickEnabled: false,
    hasEnded: false,
    isValid: true,
  );
}
