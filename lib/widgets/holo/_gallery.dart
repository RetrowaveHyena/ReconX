import 'package:flutter/material.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/holo/holo_avatar.dart';
import 'package:recon/widgets/holo/holo_chip.dart';
import 'package:recon/widgets/holo/holo_field.dart';
import 'package:recon/widgets/holo/holo_panel.dart';
import 'package:recon/widgets/holo/holo_section_header.dart';
import 'package:recon/widgets/holo/holo_status_pill.dart';

/// Visual gallery for the Holo widget primitives. Eye-balling surface
/// for `HoloAvatar`, `HoloStatusPill`, `HoloChip`, `HoloSectionHeader`,
/// `HoloPanel`, and `HoloField` in every documented variant.
///
/// Boot via the alt entry at `lib/main_holo_widgets_preview.dart`.
class HoloWidgetGallery extends StatefulWidget {
  const HoloWidgetGallery({super.key});

  @override
  State<HoloWidgetGallery> createState() => _HoloWidgetGalleryState();
}

class _HoloWidgetGalleryState extends State<HoloWidgetGallery> {
  late final TextEditingController _identity =
      TextEditingController(text: 'Nutcake');
  late final TextEditingController _passcode = TextEditingController();
  late final TextEditingController _totp = TextEditingController(text: '4 2 0');

  @override
  void dispose() {
    _identity.dispose();
    _passcode.dispose();
    _totp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: HoloBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
            children: [
              const HoloSectionHeader(title: 'AVATAR'),
              const SizedBox(height: 14),
              const _AvatarRow(),
              const SizedBox(height: 28),
              const HoloSectionHeader(
                title: 'PRESENCE',
                count: 5,
                color: HoloColors.green,
              ),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 18,
                runSpacing: 12,
                children: [
                  HoloStatusPill(presence: HoloPresence.online),
                  HoloStatusPill(presence: HoloPresence.immersed),
                  HoloStatusPill(presence: HoloPresence.away),
                  HoloStatusPill(presence: HoloPresence.private),
                  HoloStatusPill(presence: HoloPresence.offline),
                ],
              ),
              const SizedBox(height: 28),
              const HoloSectionHeader(
                title: 'CHIP',
                color: HoloColors.magenta,
              ),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  HoloChip(label: 'OUTLINE'),
                  HoloChip(label: 'FILL', fill: true),
                  HoloChip(label: 'GLOW', fill: true, glow: true),
                  HoloChip(label: 'AMBER', color: HoloColors.amber),
                  HoloChip(
                    label: 'MAGENTA',
                    color: HoloColors.magenta,
                    fill: true,
                    glow: true,
                  ),
                  HoloChip(
                    label: '> ESTABLISH LINK',
                    color: HoloColors.cyan,
                    fill: true,
                    glow: true,
                    big: true,
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const HoloSectionHeader(
                title: 'PANEL',
                color: HoloColors.cyan,
              ),
              const SizedBox(height: 14),
              HoloPanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  children: const [
                    Text(
                      HoloGlyphs.diamondOutline,
                      style: TextStyle(color: HoloColors.cyan),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'QUERY contact ${HoloGlyphs.bullet} session '
                      '${HoloGlyphs.bullet} tag',
                      style: TextStyle(
                        fontFamily: HoloType.monoFamily,
                        fontSize: 11,
                        color: HoloColors.dim,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              HoloPanel(
                accent: HoloColors.magenta,
                color: const Color.fromRGBO(255, 94, 213, 0.04),
                chamfer: const HoloChamfer.opposite(size: 10),
                padding: const EdgeInsets.all(10),
                child: const _RequestsPanelBody(),
              ),
              const SizedBox(height: 12),
              HoloPanel(
                chamfer: const HoloChamfer.all(size: 12),
                glow: HoloColors.cyan,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: const [
                    HoloAvatar(label: 'Medra', hue: 280, size: 42, vr: true),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Medra',
                            style: TextStyle(
                              fontFamily: HoloType.displayFamily,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: HoloColors.text,
                            ),
                          ),
                          SizedBox(height: 4),
                          HoloStatusPill(presence: HoloPresence.immersed),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const HoloSectionHeader(
                title: 'FIELD',
                color: HoloColors.amber,
              ),
              const SizedBox(height: 14),
              const HoloFieldLabel(label: 'IDENTITY'),
              const SizedBox(height: 6),
              HoloField(controller: _identity, hintText: 'username'),
              const SizedBox(height: 14),
              const HoloFieldLabel(label: 'PASSCODE'),
              const SizedBox(height: 6),
              HoloField(
                controller: _passcode,
                obscureText: true,
                hintText: '............',
              ),
              const SizedBox(height: 14),
              const HoloFieldLabel(label: 'TOTP', hint: '6-digit'),
              const SizedBox(height: 6),
              HoloField(controller: _totp, keyboardType: TextInputType.number),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarRow extends StatelessWidget {
  const _AvatarRow();

  @override
  Widget build(BuildContext context) {
    const samples = [
      ('N', 195.0, false),
      ('M', 280.0, true),
      ('R', 35.0, true),
      ('F', 200.0, false),
      ('J', 100.0, false),
      ('S', 150.0, false),
      ('E', 60.0, false),
      ('Q', 80.0, false),
    ];
    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        for (final (label, hue, vr) in samples)
          HoloAvatar(label: label, hue: hue, size: 36, vr: vr),
        const HoloAvatar(label: 'X', hue: 195, size: 56, vr: true),
      ],
    );
  }
}

class _RequestsPanelBody extends StatelessWidget {
  const _RequestsPanelBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          '${HoloGlyphs.diamondFilled} 2 INCOMING REQUESTS',
          style: TextStyle(
            fontFamily: HoloType.monoFamily,
            fontSize: 9,
            letterSpacing: HoloType.ls2,
            color: HoloColors.magenta,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'kira_aurora ${HoloGlyphs.bullet} ferrofluid',
          style: TextStyle(
            fontFamily: HoloType.bodyFamily,
            fontSize: 12,
            color: HoloColors.text,
          ),
        ),
      ],
    );
  }
}
