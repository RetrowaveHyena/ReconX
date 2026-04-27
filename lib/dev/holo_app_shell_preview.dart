import 'package:flutter/material.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/holo/holo_app_bar.dart';
import 'package:recon/widgets/holo/holo_bottom_nav.dart';
import 'package:recon/widgets/holo/holo_chip.dart';
import 'package:recon/widgets/holo/holo_section_header.dart';

/// Headless preview for the global Holo app shell (`HoloAppBar` +
/// `HoloBottomNav` over `HoloBackground`). No auth, no hub, no hive,
/// no providers; the appbar's presence cluster auto-collapses when no
/// `MessagingClient` is in scope.
///
/// Boot via the alt entry at `lib/main_holo_app_shell_preview.dart`.
class HoloAppShellPreview extends StatefulWidget {
  const HoloAppShellPreview({super.key});

  @override
  State<HoloAppShellPreview> createState() => _HoloAppShellPreviewState();
}

class _HoloAppShellPreviewState extends State<HoloAppShellPreview> {
  static const _tabs = <String>['CHAT', 'SES', 'WLD', 'INV'];

  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: HoloAppBar(
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.filter_alt_outlined),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: HoloBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HoloSectionHeader(title: 'APP SHELL PREVIEW'),
                const SizedBox(height: 18),
                Text(
                  '${HoloGlyphs.diamondOutline} TAB ${_selected + 1} / ${_tabs.length}',
                  style: const TextStyle(
                    fontFamily: HoloType.monoFamily,
                    fontSize: 11,
                    letterSpacing: HoloType.ls2,
                    color: HoloColors.cyan,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _tabs[_selected],
                  style: const TextStyle(
                    fontFamily: HoloType.displayFamily,
                    fontSize: 36,
                    fontWeight: FontWeight.w600,
                    color: HoloColors.text,
                  ),
                ),
                const SizedBox(height: 24),
                const Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    HoloChip(label: 'OUTLINE'),
                    HoloChip(label: 'FILL', fill: true),
                    HoloChip(
                      label: 'GLOW',
                      fill: true,
                      glow: true,
                      color: HoloColors.cyan,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: HoloBottomNav(
        tabs: _tabs,
        selectedIndex: _selected,
        onSelect: (i) => setState(() => _selected = i),
      ),
    );
  }
}
