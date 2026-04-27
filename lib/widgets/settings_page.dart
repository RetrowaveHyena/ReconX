import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:recon/client_holder.dart';
import 'package:recon/clients/settings_client.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/holo/holo_chip.dart';
import 'package:recon/widgets/holo/holo_panel.dart';
import 'package:recon/widgets/holo/holo_section_header.dart';
import 'package:recon/widgets/holo/holo_toggle.dart';
import 'package:url_launcher/url_launcher.dart';

const String _kRepoUrl = 'https://github.com/Nutcake/ReCon';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: const _SettingsHeader(),
      body: HoloBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: const [
                  _Section(
                    header: HoloSectionHeader(title: 'APPEARANCE'),
                    rows: [_ThemeRow()],
                  ),
                  SizedBox(height: 20),
                  _Section(
                    header: HoloSectionHeader(
                      title: 'NOTIFICATIONS',
                      color: HoloColors.amber,
                    ),
                    rows: [_NotificationsRow()],
                  ),
                  SizedBox(height: 20),
                  _Section(
                    header: HoloSectionHeader(
                      title: 'ACCOUNT',
                      color: HoloColors.magenta,
                    ),
                    rows: [_DisconnectRow()],
                  ),
                  SizedBox(height: 20),
                  _Section(
                    header: HoloSectionHeader(title: 'ABOUT'),
                    rows: [
                      _VersionRow(),
                      _AboutLink(label: 'GITHUB', url: _kRepoUrl),
                      _AboutLink(label: 'LICENSES', url: null),
                      _AboutLink(label: 'CREDITS', url: null),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Thin header strip used in place of the global [HoloAppBar] on
/// pushed sub-routes. Back arrow on the left, mono `◇ SETTINGS` label,
/// faint cyan hairline along the top to read continuous with the
/// background gradient.
class _SettingsHeader extends StatelessWidget implements PreferredSizeWidget {
  const _SettingsHeader();

  static const double _height = 48;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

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
          height: _height,
          child: Stack(
            children: [
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Color.fromRGBO(94, 226, 255, 0.4),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: HoloColors.cyan),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Text(
                    '${HoloGlyphs.diamondOutline} SETTINGS',
                    style: TextStyle(
                      fontFamily: HoloType.monoFamily,
                      fontSize: 11,
                      letterSpacing: HoloType.ls3,
                      color: HoloColors.cyan,
                      fontWeight: FontWeight.w600,
                    ),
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

/// One titled group: a [HoloSectionHeader] above a [HoloPanel] that
/// contains every row in the group, with a hairline divider between
/// rows so a multi-row group stays scannable without per-row chrome.
class _Section extends StatelessWidget {
  const _Section({required this.header, required this.rows});

  final Widget header;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10, left: 2),
          child: header,
        ),
        HoloPanel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: HoloColors.line,
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Standard row inside a [_Section]: Inter 14 label flush left, [trailing]
/// flush right, consistent vertical padding so adjacent rows line up.
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.label,
    required this.trailing,
    this.onTap,
  });

  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: HoloType.bodyFamily,
                fontSize: 14,
                color: HoloColors.text,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
    if (onTap == null) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: row,
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow();

  @override
  Widget build(BuildContext context) {
    return _SettingsRow(
      label: 'Theme',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          HoloChip(label: 'DARK', fill: true, glow: true),
          SizedBox(width: 8),
          // Light theme is a follow-up; the chip stays in dim outline so
          // the picker telegraphs intent without lying about availability.
          HoloChip(label: 'LIGHT', color: HoloColors.faint),
        ],
      ),
    );
  }
}

class _NotificationsRow extends StatefulWidget {
  const _NotificationsRow();

  @override
  State<_NotificationsRow> createState() => _NotificationsRowState();
}

class _NotificationsRowState extends State<_NotificationsRow> {
  late SettingsClient _settings;
  late bool _enabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _settings = ClientHolder.of(context).settingsClient;
    _enabled = !_settings.currentSettings.notificationsDenied.valueOrDefault;
  }

  Future<void> _setEnabled(bool value) async {
    setState(() => _enabled = value);
    await _settings.changeSettings(
      _settings.currentSettings.copyWith(notificationsDenied: !value),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SettingsRow(
      label: 'Push notifications',
      onTap: () => _setEnabled(!_enabled),
      trailing: HoloToggle(value: _enabled, onChanged: _setEnabled),
    );
  }
}

class _DisconnectRow extends StatelessWidget {
  const _DisconnectRow();

  Future<void> _confirm(BuildContext context) async {
    final apiClient = ClientHolder.of(context).apiClient;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (context) => AlertDialog(
        title: const Text('Disconnect?'),
        content: const Text(
          'You will be returned to the sign-in screen. Pending uploads abort.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: HoloColors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('DISCONNECT'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await apiClient.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SettingsRow(
      label: 'Sign out of this account',
      trailing: HoloChip(
        label: '${HoloGlyphs.triangleRight} DISCONNECT',
        color: HoloColors.red,
        fill: true,
        glow: true,
        onTap: () => _confirm(context),
      ),
    );
  }
}

class _VersionRow extends StatefulWidget {
  const _VersionRow();

  @override
  State<_VersionRow> createState() => _VersionRowState();
}

class _VersionRowState extends State<_VersionRow> {
  String? _version;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (!mounted) return;
      setState(() => _version = info.version);
    });
  }

  @override
  Widget build(BuildContext context) {
    return _SettingsRow(
      label: 'Version',
      trailing: Text(
        _version == null ? '' : 'v${_version!}',
        style: const TextStyle(
          fontFamily: HoloType.monoFamily,
          fontSize: 12,
          color: HoloColors.cyan,
        ),
      ),
    );
  }
}

class _AboutLink extends StatelessWidget {
  const _AboutLink({required this.label, required this.url});

  final String label;
  final String? url;

  Future<void> _activate(BuildContext context) async {
    if (url != null) {
      await launchUrl(Uri.parse(url!), mode: LaunchMode.externalApplication);
      return;
    }
    if (label == 'LICENSES') {
      showLicensePage(context: context, applicationName: 'ReCon');
      return;
    }
    if (label == 'CREDITS') {
      await showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.7),
        builder: (context) => AlertDialog(
          title: const Text('Credits'),
          content: const Text('Created by Nutcake with love <3'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CLOSE'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SettingsRow(
      label: label,
      onTap: () => _activate(context),
      trailing: const Icon(
        Icons.chevron_right,
        size: 16,
        color: HoloColors.dim,
      ),
    );
  }
}

/// Legacy Material-styled section header. Still imported by
/// [WorldView] and [SessionView] which have not yet been ported to the
/// Holo language; will be retired alongside those redesigns.
class ListSectionHeader extends StatelessWidget {
  const ListSectionHeader({
    required this.leadingText,
    this.trailingText,
    this.showLine = true,
    super.key,
  });

  final String leadingText;
  final String? trailingText;
  final bool showLine;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        );
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Text(leadingText, style: textTheme),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: Colors.white12,
              height: showLine ? 1 : 0,
            ),
          ),
          if (trailingText != null) Text(trailingText!, style: textTheme),
        ],
      ),
    );
  }
}
