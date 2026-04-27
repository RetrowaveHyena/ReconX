import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:recon/apis/user_api.dart';
import 'package:recon/auxiliary.dart';
import 'package:recon/client_holder.dart';
import 'package:recon/models/personal_profile.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/default_error_widget.dart';
import 'package:recon/widgets/holo/holo_avatar.dart';
import 'package:recon/widgets/holo/holo_panel.dart';
import 'package:recon/widgets/holo/holo_status_pill.dart';

/// Holo identity card. Renders the signed-in user's avatar, handle, uid,
/// presence, supporter and 2FA pills, and storage budget. Wired from
/// `FriendsListAppBar` via `showDialog`; the call site sets the scrim to
/// 0.7 alpha to match the modal-on-grid pattern from holo.jsx.
class MyProfileDialog extends StatefulWidget {
  const MyProfileDialog({super.key});

  @override
  State<MyProfileDialog> createState() => _MyProfileDialogState();
}

class _MyProfileDialogState extends State<MyProfileDialog> {
  ClientHolder? _clientHolder;
  Future<PersonalProfile>? _personalProfileFuture;
  Future<StorageQuota>? _storageQuotaFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final clientHolder = ClientHolder.of(context);
    if (_clientHolder != clientHolder) {
      _clientHolder = clientHolder;
      final apiClient = _clientHolder!.apiClient;
      _personalProfileFuture = UserApi.getPersonalProfile(apiClient);
      _storageQuotaFuture = UserApi.getStorageQuota(apiClient);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: HoloPanel(
          color: Color.alphaBlend(HoloColors.panel2, HoloColors.bg),
          chamfer: const HoloChamfer.opposite(size: 12),
          padding: const EdgeInsets.all(20),
          child: FutureBuilder<PersonalProfile>(
            future: _personalProfileFuture,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return MyProfileBody(
                  profile: snapshot.data!,
                  storageFuture: _storageQuotaFuture,
                );
              }
              if (snapshot.hasError) {
                return DefaultErrorWidget(
                  message: snapshot.error.toString(),
                  onRetry: () {
                    setState(() {
                      _personalProfileFuture = UserApi.getPersonalProfile(
                        ClientHolder.of(context).apiClient,
                      );
                    });
                  },
                );
              }
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 64),
                child: Center(
                  child: CircularProgressIndicator(color: HoloColors.cyan),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Rendered profile contents. Public so preview canvases (and tests)
/// can hand it a synthetic profile without booting the API client.
class MyProfileBody extends StatelessWidget {
  const MyProfileBody({
    required this.profile,
    required this.storageFuture,
    super.key,
  });

  final PersonalProfile profile;
  final Future<StorageQuota>? storageFuture;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ProfileHeader(profile: profile),
        const SizedBox(height: 18),
        _BioPanel(profile: profile),
        const SizedBox(height: 16),
        _AccountFlags(profile: profile),
        const SizedBox(height: 16),
        _StoragePanel(future: storageFuture),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final PersonalProfile profile;

  @override
  Widget build(BuildContext context) {
    final iconUri = Aux.resdbToHttp(profile.userProfile.iconUrl);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: iconUri.isEmpty
              ? HoloAvatar(label: profile.username, hue: _hueFor(profile.id))
              : CachedNetworkImage(
                  imageUrl: iconUri,
                  imageBuilder: (context, image) => HoloAvatar(
                    label: profile.username,
                    hue: _hueFor(profile.id),
                    size: 64,
                    imageProvider: image,
                  ),
                  placeholder: (context, _) => HoloAvatar(
                    label: profile.username,
                    hue: _hueFor(profile.id),
                    size: 64,
                  ),
                  errorWidget: (context, _, __) => HoloAvatar(
                    label: profile.username,
                    hue: _hueFor(profile.id),
                    size: 64,
                  ),
                ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                profile.username,
                style: const TextStyle(
                  fontFamily: HoloType.displayFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: HoloColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatUid(profile.id),
                style: const TextStyle(
                  fontFamily: HoloType.monoFamily,
                  fontSize: 9,
                  color: HoloColors.faint,
                  letterSpacing: HoloType.ls1,
                ),
              ),
              const SizedBox(height: 8),
              const HoloStatusPill(presence: HoloPresence.online),
            ],
          ),
        ),
      ],
    );
  }

  /// Stable hue derived from the Resonite user id so the avatar gradient
  /// stays the same across sessions for the same account.
  static double _hueFor(String id) {
    if (id.isEmpty) return 195;
    return (id.codeUnits.fold<int>(0, (a, b) => a + b) * 13 % 360).toDouble();
  }

  /// `U-1234-ABCD-5678` style id; pads or truncates so the result is a
  /// constant 14-char glyph in the mono row even when the underlying id
  /// is longer or shorter.
  static String _formatUid(String id) {
    final cleaned = id.replaceAll(RegExp('[^A-Za-z0-9]'), '').toUpperCase();
    if (cleaned.isEmpty) return 'U-XXXX-XXXX-XXXX';
    final padded = cleaned.padRight(12, 'X').substring(0, 12);
    return 'U-${padded.substring(0, 4)}-${padded.substring(4, 8)}-${padded.substring(8)}';
  }
}

class _BioPanel extends StatelessWidget {
  const _BioPanel({required this.profile});

  final PersonalProfile profile;

  @override
  Widget build(BuildContext context) {
    final hasBio = profile.userProfile.description?.trim().isNotEmpty ?? false;
    return HoloPanel(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '${HoloGlyphs.diamondOutline} BIO',
            style: TextStyle(
              fontFamily: HoloType.monoFamily,
              fontSize: 9,
              letterSpacing: HoloType.ls25,
              color: HoloColors.cyan,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasBio
                ? profile.userProfile.description!.trim()
                : 'No bio. Edit on resonite.com.',
            style: TextStyle(
              fontFamily: HoloType.bodyFamily,
              fontSize: 13,
              height: 1.4,
              color: hasBio ? HoloColors.text : HoloColors.dim,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountFlags extends StatelessWidget {
  const _AccountFlags({required this.profile});

  final PersonalProfile profile;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMd();
    final rows = <(String, String, Color)>[
      ('EMAIL', profile.email, HoloColors.text),
      (
        '2FA',
        profile.twoFactor ? 'ENABLED' : 'DISABLED',
        profile.twoFactor ? HoloColors.green : HoloColors.faint,
      ),
      (
        'PATREON',
        profile.isPatreonSupporter ? 'ACTIVE' : 'INACTIVE',
        profile.isPatreonSupporter ? HoloColors.amber : HoloColors.faint,
      ),
      (
        'STRIPE',
        profile.isStripeSupporter ? 'ACTIVE' : 'INACTIVE',
        profile.isStripeSupporter ? HoloColors.amber : HoloColors.faint,
      ),
      if (profile.publicBanExpiration?.isAfter(DateTime.now()) ?? false)
        (
          'BAN',
          dateFormat.format(profile.publicBanExpiration!).toUpperCase(),
          HoloColors.red,
        ),
    ];
    return HoloPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        children: [
          for (final (label, value, color) in rows) _FlagRow(
            label: label,
            value: value,
            valueColor: color,
          ),
        ],
      ),
    );
  }
}

class _FlagRow extends StatelessWidget {
  const _FlagRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  /// Width of the label column. Wide enough to seat the longest label
  /// in this list ('PATREON' at mono 10 / ls 2 lands around 60px) with
  /// breathing room, so every row's value column starts at the same x.
  static const double _labelColumnWidth = 80;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: _labelColumnWidth,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: HoloType.monoFamily,
                fontSize: 10,
                letterSpacing: HoloType.ls2,
                color: HoloColors.dim,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: HoloType.monoFamily,
                fontSize: 11,
                letterSpacing: HoloType.ls1,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoragePanel extends StatelessWidget {
  const _StoragePanel({required this.future});

  final Future<StorageQuota>? future;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<StorageQuota>(
      future: future,
      builder: (context, snapshot) {
        final storage = snapshot.data;
        return _StorageBar(
          usedBytes: storage?.usedBytes ?? 0,
          maxBytes: storage?.fullQuotaBytes ?? 1,
        );
      },
    );
  }
}

/// Cyan/red usage bar. Resonite reports bytes; the labels render as GiB
/// to match the in-game display.
class _StorageBar extends StatelessWidget {
  const _StorageBar({required this.usedBytes, required this.maxBytes});

  final int usedBytes;
  final int maxBytes;

  static const double _bytesToGiB = 9.3132257461548e-10;

  @override
  Widget build(BuildContext context) {
    final used = usedBytes * _bytesToGiB;
    final total = maxBytes * _bytesToGiB;
    final ratio = (usedBytes / maxBytes).clamp(0.0, 1.0);
    final fill = ratio > 0.95 ? HoloColors.red : HoloColors.cyan;
    return HoloPanel(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '${HoloGlyphs.diamondOutline} STORAGE',
                style: TextStyle(
                  fontFamily: HoloType.monoFamily,
                  fontSize: 9,
                  letterSpacing: HoloType.ls25,
                  color: HoloColors.cyan,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${used.toStringAsFixed(2)} / ${total.toStringAsFixed(2)} GiB',
                style: const TextStyle(
                  fontFamily: HoloType.monoFamily,
                  fontSize: 10,
                  letterSpacing: HoloType.ls1,
                  color: HoloColors.dim,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 6,
            child: Stack(
              children: [
                const Positioned.fill(child: ColoredBox(color: HoloColors.line)),
                FractionallySizedBox(
                  widthFactor: ratio,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fill,
                      boxShadow: HoloGlow.of(fill, intensity: 0.4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
