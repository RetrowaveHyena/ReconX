import 'package:flutter_test/flutter_test.dart';
import 'package:recon/models/users/friend.dart';
import 'package:recon/models/users/friend_status.dart';
import 'package:recon/models/users/online_status.dart';
import 'package:recon/models/users/user_profile.dart';
import 'package:recon/models/users/user_status.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/friends/friend_presence.dart';

Friend _f({
  required OnlineStatus status,
  String device = 'Screen',
  UserSessionType type = UserSessionType.graphicalClient,
}) {
  return Friend(
    contactUserId: 'U-test',
    contactUsername: 'test',
    ownerId: 'U-test',
    userStatus: UserStatus.empty().copyWith(
      onlineStatus: status,
      outputDevice: device,
      sessionType: type,
    ),
    userProfile: UserProfile.empty(),
    contactStatus: ContactStatus.accepted,
    latestMessageTime: DateTime.fromMillisecondsSinceEpoch(0),
    isAccepted: true,
  );
}

void main() {
  group('isImmersed', () {
    test('headset on a sociable user is immersed', () {
      expect(
        isImmersed(_f(status: OnlineStatus.sociable, device: 'Headset')),
        isTrue,
      );
    });
    test('standalone is immersed', () {
      expect(
        isImmersed(_f(status: OnlineStatus.online, device: 'Standalone')),
        isTrue,
      );
    });
    test('screen device is not immersed', () {
      expect(
        isImmersed(_f(status: OnlineStatus.online, device: 'Screen')),
        isFalse,
      );
    });
    test('offline is never immersed even on a headset', () {
      expect(
        isImmersed(_f(status: OnlineStatus.offline, device: 'Headset')),
        isFalse,
      );
    });
    test('headless is never immersed', () {
      expect(
        isImmersed(
          _f(
            status: OnlineStatus.online,
            device: 'Headset',
            type: UserSessionType.headless,
          ),
        ),
        isFalse,
      );
    });
  });

  group('holoPresenceOf', () {
    test('headset + online -> immersed', () {
      expect(
        holoPresenceOf(_f(status: OnlineStatus.online, device: 'Headset')),
        HoloPresence.immersed,
      );
    });
    test('screen + sociable -> online', () {
      expect(
        holoPresenceOf(_f(status: OnlineStatus.sociable)),
        HoloPresence.online,
      );
    });
    test('away -> away', () {
      expect(
        holoPresenceOf(_f(status: OnlineStatus.away)),
        HoloPresence.away,
      );
    });
    test('busy -> away (collapsed bucket)', () {
      expect(
        holoPresenceOf(_f(status: OnlineStatus.busy)),
        HoloPresence.away,
      );
    });
    test('offline -> offline', () {
      expect(
        holoPresenceOf(_f(status: OnlineStatus.offline)),
        HoloPresence.offline,
      );
    });
    test('invisible -> offline', () {
      expect(
        holoPresenceOf(_f(status: OnlineStatus.invisible)),
        HoloPresence.offline,
      );
    });
    test('headless online stays out of the immersed bucket', () {
      expect(
        holoPresenceOf(
          _f(
            status: OnlineStatus.online,
            device: 'Headset',
            type: UserSessionType.headless,
          ),
        ),
        HoloPresence.online,
      );
    });
  });
}
