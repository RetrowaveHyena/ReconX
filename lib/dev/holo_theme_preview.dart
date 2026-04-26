import 'package:flutter/material.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Visual canvas for [HoloTheme]. Renders a representative slice of
/// Material widgets so any drift between the component themes wired
/// in `lib/theme/holo_theme.dart` and the on-screen result shows up at
/// a glance. Boot via `lib/main_holo_theme_preview.dart`:
///
///     flutter run -d chrome -t lib/main_holo_theme_preview.dart
class HoloThemePreview extends StatefulWidget {
  const HoloThemePreview({super.key});

  @override
  State<HoloThemePreview> createState() => _HoloThemePreviewState();
}

class _HoloThemePreviewState extends State<HoloThemePreview> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('ReCon - Holo theme'),
        actions: const [
          Icon(Icons.search),
          SizedBox(width: 16),
          Icon(Icons.more_vert),
          SizedBox(width: 8),
        ],
      ),
      body: HoloBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 84, 24, 96),
            children: [
              _SectionHeader(label: 'TYPE SCALE'),
              const SizedBox(height: 12),
              Text('displayLarge', style: t.textTheme.displayLarge),
              Text('headlineMedium', style: t.textTheme.headlineMedium),
              Text('titleLarge', style: t.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                'bodyLarge - Inter at 16/500 reads cleanly over the lattice.',
                style: t.textTheme.bodyLarge,
              ),
              Text(
                'bodyMedium - regular contact-row prose lives here.',
                style: t.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text('LABEL LARGE - LS 2', style: t.textTheme.labelLarge),
              Text('LABEL MEDIUM - LS 2', style: t.textTheme.labelMedium),
              Text('LABEL SMALL - LS 1.5', style: t.textTheme.labelSmall),
              const SizedBox(height: 28),
              _SectionHeader(label: 'BUTTONS'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton(onPressed: () {}, child: const Text('FILLED')),
                  ElevatedButton(
                    onPressed: () {},
                    child: const Text('ELEVATED'),
                  ),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('OUTLINED'),
                  ),
                  TextButton(onPressed: () {}, child: const Text('TEXT')),
                  const FilledButton(
                    onPressed: null,
                    child: Text('DISABLED'),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _SectionHeader(label: 'INPUT'),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'CONTACT QUERY',
                  hintText: 'name, session, tag',
                  prefixIcon: Icon(Icons.search),
                ),
                style: t.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'TOKEN',
                  helperText: 'paste from /me page',
                  errorText: 'expired',
                ),
                style: t.textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              _SectionHeader(label: 'CHIPS + DIVIDER'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final l in const ['DEV', 'OFC', 'PUB', 'CON'])
                    Chip(label: Text(l)),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 28),
              _SectionHeader(label: 'FEEDBACK'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton(
                    onPressed: () => _showSnackBar(context),
                    child: const Text('SNACK'),
                  ),
                  OutlinedButton(
                    onPressed: () => _showDialog(context),
                    child: const Text('DIALOG'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'CONTACTS',
          ),
          NavigationDestination(
            icon: Icon(Icons.public_outlined),
            selectedIcon: Icon(Icons.public),
            label: 'SESSIONS',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'INVENTORY',
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('SIGNAL ROUTED VIA CLOUDX'),
        action: SnackBarAction(label: 'DISMISS', onPressed: () {}),
      ),
    );
  }

  Future<void> _showDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm logout'),
        content: const Text(
          'You will be returned to the login screen. Pending uploads abort.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('LOGOUT'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          HoloGlyphs.diamondFilled,
          style: TextStyle(color: HoloColors.cyan, fontSize: 14),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontFamily: HoloType.monoFamily,
            color: HoloColors.cyan,
            fontSize: 11,
            letterSpacing: HoloType.ls25,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(child: Divider(color: HoloColors.line)),
      ],
    );
  }
}
