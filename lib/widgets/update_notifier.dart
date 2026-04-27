import 'package:flutter/material.dart';
import 'package:recon/client_holder.dart';
import 'package:recon/models/sem_ver.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/holo/holo_chip.dart';
import 'package:recon/widgets/holo/holo_panel.dart';
import 'package:url_launcher/url_launcher.dart';

const String _kReleaseUrl = 'https://github.com/Nutcake/ReCon/releases/latest';

/// Magenta-accent modal that surfaces when GitHub reports a version
/// newer than the bundled one. Two actions: open the release page in the
/// system browser, or stash the dismissed version so we stop nagging
/// until the next release.
class UpdateNotifier extends StatelessWidget {
  const UpdateNotifier({
    required this.remoteVersion,
    required this.localVersion,
    super.key,
  });

  final SemVer remoteVersion;
  final SemVer localVersion;

  void _dismiss(BuildContext context) {
    final sClient = ClientHolder.of(context).settingsClient;
    sClient.changeSettings(
      sClient.currentSettings.copyWith(
        lastDismissedVersion: remoteVersion.toString(),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _install() async {
    await launchUrl(Uri.parse(_kReleaseUrl), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: HoloPanel(
          // Neutral panel surface; the magenta hue lives in the border
          // and glow only. The literal magenta-fill reading from the
          // requests-panel pattern (holo.jsx:163) blends with the
          // header at this scale and reads as flat purple.
          color: Color.alphaBlend(HoloColors.panel2, HoloColors.bg),
          accent: HoloColors.magenta,
          chamfer: const HoloChamfer.opposite(size: 12),
          padding: const EdgeInsets.all(20),
          glow: HoloColors.magenta,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '${HoloGlyphs.diamondFilled} UPDATE AVAILABLE',
                style: TextStyle(
                  fontFamily: HoloType.monoFamily,
                  fontSize: 9,
                  letterSpacing: HoloType.ls25,
                  color: HoloColors.magenta,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              _VersionDiff(
                local: localVersion,
                remote: remoteVersion,
              ),
              const SizedBox(height: 14),
              const Text(
                'A new release of ReCon is available on GitHub.',
                style: TextStyle(
                  fontFamily: HoloType.bodyFamily,
                  fontSize: 14,
                  color: HoloColors.dim,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  HoloChip(
                    label: '${HoloGlyphs.triangleRight} INSTALL',
                    color: HoloColors.cyan,
                    fill: true,
                    glow: true,
                    onTap: _install,
                  ),
                  const SizedBox(width: 10),
                  HoloChip(
                    label: 'LATER',
                    color: HoloColors.dim,
                    onTap: () => _dismiss(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VersionDiff extends StatelessWidget {
  const _VersionDiff({required this.local, required this.remote});

  final SemVer local;
  final SemVer remote;

  @override
  Widget build(BuildContext context) {
    // Old version uses HoloColors.dim rather than .faint so it stays
    // legible on the neutral panel surface; .faint dropped below the
    // contrast floor against the magenta-tinted backdrop in the prior
    // attempt and remained too quiet even after the fill came off.
    const dim = TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: HoloColors.dim,
    );
    const accent = TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: HoloColors.text,
    );
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(text: 'v$local', style: dim),
          const TextSpan(
            text: '  ${HoloGlyphs.triangleRight}  ',
            style: TextStyle(color: HoloColors.magenta, fontSize: 18),
          ),
          TextSpan(text: 'v$remote', style: accent),
        ],
      ),
    );
  }
}
