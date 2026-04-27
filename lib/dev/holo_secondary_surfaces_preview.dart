import 'package:flutter/material.dart';
import 'package:recon/client_holder.dart';
import 'package:recon/clients/api_client.dart';
import 'package:recon/clients/settings_client.dart';
import 'package:recon/models/authentication_data.dart';
import 'package:recon/models/personal_profile.dart';
import 'package:recon/models/sem_ver.dart';
import 'package:recon/models/settings.dart';
import 'package:recon/models/users/user_profile.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_theme.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/default_error_widget.dart';
import 'package:recon/widgets/holo/holo_panel.dart';
import 'package:recon/widgets/my_profile_dialog.dart';
import 'package:recon/widgets/settings_page.dart';
import 'package:recon/widgets/update_notifier.dart';

/// Standalone preview canvas for the four redesigned secondary surfaces.
///
/// Routes:
///
///   /            picker for the four surfaces
///   /settings    SettingsPage at the current viewport (resize for mobile)
///   /profile     MyProfileDialog over the home backdrop
///   /update      UpdateNotifier over the home backdrop
///   /error       DefaultErrorWidget standalone
///
/// Boot via the alt entry at `lib/main_holo_secondary_surfaces_preview.dart`:
///
///     flutter run -d chrome -t lib/main_holo_secondary_surfaces_preview.dart
///
/// Drive the URL bar to switch routes; resize the window to inspect each
/// surface at desktop and mobile breakpoints.
class HoloSecondarySurfacesPreview extends StatelessWidget {
  const HoloSecondarySurfacesPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return ClientsScope(
      builder: (innerContext) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: HoloTheme.dark(),
          // initialRoute is intentionally omitted; on web, MaterialApp
          // derives the initial route from the URL hash so links like
          // `#/settings` jump straight to that surface.
          onGenerateRoute: _generateRoute,
        );
      },
    );
  }

  static Route<void>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/settings':
        return MaterialPageRoute<void>(
          builder: (_) => const SettingsPage(),
        );
      case '/profile':
        return MaterialPageRoute<void>(
          builder: (_) => _ModalCanvas(
            child: HoloPanel(
              color: Color.alphaBlend(HoloColors.panel2, HoloColors.bg),
              chamfer: const HoloChamfer.opposite(size: 12),
              padding: const EdgeInsets.all(20),
              child: MyProfileBody(
                profile: _sampleProfile,
                storageFuture: Future.value(_sampleQuota),
              ),
            ),
          ),
        );
      case '/update':
        return MaterialPageRoute<void>(
          builder: (_) => _ModalCanvas(
            child: UpdateNotifier(
              remoteVersion: SemVer(major: 0, minor: 7, patch: 5),
              localVersion: SemVer(major: 0, minor: 7, patch: 4),
            ),
          ),
        );
      case '/error':
        return MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            backgroundColor: Colors.transparent,
            body: HoloBackground(
              child: const SafeArea(
                child: DefaultErrorWidget(
                  title: 'No Sessions Found',
                  message: 'Try to adjust your filters.',
                ),
              ),
            ),
          ),
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const _Picker(),
        );
    }
  }
}

/// Provides a stub `ClientHolder` above [MaterialApp] so every preview
/// route inherits the same fake settings/api clients without each route
/// builder re-wiring them.
class ClientsScope extends StatelessWidget {
  const ClientsScope({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return ClientHolder(
      settingsClient: _StubSettingsClient(),
      apiClient: ApiClient(
        authenticationData: AuthenticationData.unauthenticated(),
      ),
      child: Builder(builder: builder),
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker();

  @override
  Widget build(BuildContext context) {
    final routes = const <(String, String)>[
      ('SETTINGS', '/settings'),
      ('PROFILE', '/profile'),
      ('UPDATE NOTIFIER', '/update'),
      ('DEFAULT ERROR', '/error'),
    ];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: HoloBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              itemCount: routes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final (label, route) = routes[i];
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pushNamed(route),
                  child: HoloPanel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${HoloGlyphs.diamondOutline}  $label',
                            style: const TextStyle(
                              fontFamily: HoloType.monoFamily,
                              fontSize: 11,
                              letterSpacing: HoloType.ls2,
                              color: HoloColors.cyan,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: HoloColors.dim,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders [child] centered over the Holo backdrop with a 0.7-alpha
/// scrim, mimicking what `showDialog(barrierColor: ...)` produces in
/// the live app so modals can be screenshotted in their actual context
/// instead of bare on a blank canvas.
class _ModalCanvas extends StatelessWidget {
  const _ModalCanvas({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: HoloBackground(child: SizedBox.shrink())),
          Positioned.fill(
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.7)),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Persistence is suppressed so the toggle visually flips without
/// touching `flutter_secure_storage` (which is unavailable in the web
/// preview).
class _StubSettingsClient extends SettingsClient {
  @override
  Future<void> changeSettings(Settings newSettings) async {}
}

final PersonalProfile _sampleProfile = PersonalProfile(
  id: 'U-7e4a-9b3c-d122',
  username: 'kira_aurora',
  email: 'kira@example.com',
  publicBanExpiration: null,
  publicBanType: null,
  twoFactor: true,
  userProfile: UserProfile(
    iconUrl: '',
    description:
        'World-builder. Ferrofluid sims, modular synths, mid-air whiteboards.',
  ),
  entitlements: const [],
  supporterMetadata: const [],
);

final StorageQuota _sampleQuota = StorageQuota(
  id: 'storage-preview',
  // 6.4 GiB used out of 10 GiB.
  usedBytes: 6871947673,
  quotaBytes: 10737418240,
  fullQuotaBytes: 10737418240,
);
