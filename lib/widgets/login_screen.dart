import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:recon/client_holder.dart';
import 'package:recon/clients/api_client.dart';
import 'package:recon/models/authentication_data.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/theme/holo_tokens.dart';
import 'package:recon/widgets/holo/holo_chip.dart';
import 'package:recon/widgets/holo/holo_field.dart';
import 'package:url_launcher/url_launcher.dart';

/// Layout breakpoint for the two-column hero/form split. Below this width
/// the form sits underneath the hero in a single scroll column.
const double _kSplitBreakpoint = 720;

/// External links surfaced in the form footer. The forgot/register pair
/// hands off to Resonite's own login flow; about points at the public
/// repo, matching the link the settings page uses.
const String _kForgotUrl = 'https://resonite.com/login';
const String _kRegisterUrl = 'https://resonite.com';
const String _kAboutUrl = 'https://github.com/Nutcake/ReCon';

class LoginScreen extends StatefulWidget {
  const LoginScreen({this.onLoginSuccessful, this.cachedUsername, super.key});

  final String? cachedUsername;
  final Function(AuthenticationData)? onLoginSuccessful;

  @override
  State<StatefulWidget> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _totpController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final FocusNode _passwordFocusNode;
  late final FocusNode _totpFocusNode;

  // Slow continuous spin for the background hex decoration; the loading
  // controller is a fast loop wrapped around the brand hex while a sign-in
  // call is in flight.
  late final AnimationController _bgRotation;
  late final AnimationController _loadingRotation;

  bool _isLoading = false;
  bool _needsTotp = false;
  bool _persistSession = true;

  @override
  void initState() {
    super.initState();
    _usernameController.text = widget.cachedUsername ?? '';
    _passwordFocusNode = FocusNode();
    _totpFocusNode = FocusNode();
    _bgRotation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 90),
    )..repeat();
    _loadingRotation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _passwordFocusNode.dispose();
    _totpFocusNode.dispose();
    _bgRotation.dispose();
    _loadingRotation.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _totpController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message.toUpperCase()),
          duration: const Duration(seconds: 4),
        ),
      );
  }

  Future<void> submit() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError('Enter a valid identity and passcode.');
      return;
    }
    setState(() {
      _isLoading = true;
    });
    unawaited(_loadingRotation.repeat());
    try {
      final authData = await ApiClient.tryLogin(
        username: _usernameController.text,
        password: _passwordController.text,
        rememberMe: _persistSession,
        rememberPass: _persistSession,
        oneTimePad: _totpController.text.isEmpty ? null : _totpController.text,
      );
      if (!authData.isAuthenticated) {
        _stopLoading();
        _showError('Server returned an invalid response.');
        return;
      }
      _stopLoading();
      await loginSuccessful(authData);
    } catch (e, s) {
      _stopLoading();
      if (e == ApiClient.totpKey) {
        final firstPrompt = !_needsTotp;
        setState(() {
          _needsTotp = true;
        });
        _showError(
          firstPrompt
              ? 'Enter your 2FA code to continue.'
              : 'That 2FA code did not work.',
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _totpFocusNode.requestFocus();
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCirc,
            );
          }
        });
      } else {
        _showError('Sign-in failed: $e');
      }
      if (kDebugMode) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: e, stack: s),
        );
      }
    }
  }

  void _stopLoading() {
    _loadingRotation
      ..stop()
      ..value = 0;
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> loginSuccessful(AuthenticationData authData) async {
    final settingsClient = ClientHolder.of(context).settingsClient;
    final notificationManager = FlutterLocalNotificationsPlugin();
    if (settingsClient.currentSettings.notificationsDenied.value == null) {
      if (context.mounted) {
        await showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('This app needs to ask your permission to send background notifications.'),
              content: const Text('Are you okay with that?'),
              actions: [
                TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    await settingsClient.changeSettings(settingsClient.currentSettings.copyWith(notificationsDenied: true));
                  },
                  child: const Text('No'),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    final requestResult = switch (Platform.operatingSystem) {
                      'android' => await notificationManager.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission(),
                      'fuschia' => null, // "fuschia" is not supported by flutter_local_notifications
                      'ios' => await notificationManager
                          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
                          ?.requestPermissions(alert: true, badge: true, sound: true),
                      'linux' => null, // don't want to deal with this right now
                      'macos' => await notificationManager
                          .resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()
                          ?.requestPermissions(alert: true, badge: true, sound: true),
                      'windows' => null, // also don't want to deal with this right now
                      _ => null,
                    };
                    await settingsClient.changeSettings(
                      settingsClient.currentSettings.copyWith(notificationsDenied: !(requestResult == null) && !requestResult),
                    );
                  },
                  child: const Text('Yes'),
                ),
              ],
            );
          },
        );
      }
    }
    await widget.onLoginSuccessful?.call(authData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HoloColors.bg,
      body: HoloBackground(
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -120,
              width: 540,
              height: 540,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.18,
                  child: RotationTransition(
                    turns: _bgRotation,
                    child: const CustomPaint(
                      painter: _NestedHexPainter(),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: AutofillGroup(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= _kSplitBreakpoint;
                    if (wide) return _buildWide();
                    return _buildNarrow();
                  },
                ),
              ),
            ),
            // Version label is bottom-left of the whole screen, not bunched
            // into the hero status row, so it reads as build metadata
            // rather than as another live transport indicator.
            Positioned(
              left: 20,
              bottom: 12,
              child: SafeArea(
                child: _VersionLabel(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWide() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 11,
          child: _Hero(loadingRotation: _loadingRotation, isLoading: _isLoading),
        ),
        SizedBox(
          width: 460,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: Color.fromRGBO(6, 8, 13, 0.6),
              border: Border(left: BorderSide(color: HoloColors.line)),
            ),
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(56, 56, 56, 56),
              child: _buildForm(),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile layout. Treat the form as the page rather than parking it
  /// underneath a marketing hero: brand strip up top, the form takes the
  /// body, status dots sit as a faint footer above the bottom-left
  /// version label.
  Widget _buildNarrow() {
    return SingleChildScrollView(
      controller: _scrollController,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height -
              MediaQuery.of(context).padding.vertical,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BrandLockup(
                loadingRotation: _loadingRotation,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 8),
              const Text(
                '${HoloGlyphs.diamondOutline} COMPANION CLIENT // RESONITE',
                style: TextStyle(
                  fontFamily: HoloType.monoFamily,
                  fontSize: 10,
                  color: HoloColors.cyan,
                  letterSpacing: HoloType.ls3,
                ),
              ),
              const SizedBox(height: 36),
              _buildForm(),
              const SizedBox(height: 40),
              const _StatusFooter(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '${HoloGlyphs.diamondOutline} AUTHENTICATE',
          style: TextStyle(
            fontFamily: HoloType.monoFamily,
            fontSize: 10,
            color: HoloColors.cyan,
            letterSpacing: HoloType.ls3,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sign in',
          style: TextStyle(
            fontFamily: HoloType.displayFamily,
            fontSize: 32,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
            color: HoloColors.text,
          ),
        ),
        const SizedBox(height: 28),
        _FieldBlock(
          label: 'IDENTITY',
          child: HoloField(
            controller: _usernameController,
            autofillHints: const [AutofillHints.username],
            textInputAction: TextInputAction.next,
            onEditingComplete: () => _passwordFocusNode.requestFocus(),
          ),
        ),
        const SizedBox(height: 18),
        _FieldBlock(
          label: 'PASSCODE',
          child: HoloField(
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
            textInputAction: _needsTotp ? TextInputAction.next : TextInputAction.done,
            onEditingComplete: () {
              if (_needsTotp) {
                _totpFocusNode.requestFocus();
              } else {
                submit();
              }
            },
          ),
        ),
        if (_needsTotp) ...[
          const SizedBox(height: 18),
          _FieldBlock(
            label: 'TOTP',
            hint: '6-digit',
            child: HoloField(
              controller: _totpController,
              focusNode: _totpFocusNode,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              onEditingComplete: submit,
            ),
          ),
        ],
        const SizedBox(height: 18),
        _PersistCheckbox(
          value: _persistSession,
          onChanged: (v) => setState(() => _persistSession = v),
        ),
        const SizedBox(height: 24),
        Center(
          child: HoloChip(
            label: _isLoading ? '~ ESTABLISHING LINK' : '${HoloGlyphs.triangleRight} ESTABLISH LINK',
            color: HoloColors.cyan,
            fill: true,
            glow: true,
            big: true,
            onTap: _isLoading ? null : submit,
          ),
        ),
        const SizedBox(height: 32),
        _FooterLink(label: 'FORGOT PASSCODE', url: _kForgotUrl),
        _FooterLink(label: 'REGISTER AT RESONITE.COM', url: _kRegisterUrl),
        _FooterLink(label: 'ABOUT RECON', url: _kAboutUrl),
      ],
    );
  }
}

class _FieldBlock extends StatelessWidget {
  const _FieldBlock({required this.label, required this.child, this.hint});

  final String label;
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              '${HoloGlyphs.diamondOutline} $label',
              style: const TextStyle(
                fontFamily: HoloType.monoFamily,
                fontSize: 9,
                letterSpacing: HoloType.ls25,
                color: HoloColors.cyan,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (hint != null) ...[
              const Spacer(),
              Text(
                hint!,
                style: const TextStyle(
                  fontFamily: HoloType.monoFamily,
                  fontSize: 9,
                  letterSpacing: HoloType.ls1,
                  color: HoloColors.faint,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _PersistCheckbox extends StatelessWidget {
  const _PersistCheckbox({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: HoloColors.cyan),
            ),
            child: value
                ? const Text(
                    'x',
                    style: TextStyle(
                      fontFamily: HoloType.monoFamily,
                      fontSize: 10,
                      height: 1,
                      color: HoloColors.cyan,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 10),
          const Text(
            'PERSIST SESSION',
            style: TextStyle(
              fontFamily: HoloType.monoFamily,
              fontSize: 10,
              color: HoloColors.dim,
              letterSpacing: HoloType.ls1,
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        child: Text(
          '${HoloGlyphs.bullet} $label',
          style: const TextStyle(
            fontFamily: HoloType.monoFamily,
            fontSize: 10,
            color: HoloColors.faint,
            letterSpacing: HoloType.ls1,
            height: 1.8,
          ),
        ),
      ),
    );
  }
}

/// Desktop hero column: brand lockup, label, headline, body, status row.
/// Mobile drops this entirely (the form is the page) and renders only the
/// brand lockup + label inline above the form.
class _Hero extends StatelessWidget {
  const _Hero({required this.loadingRotation, required this.isLoading});

  final AnimationController loadingRotation;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(56, 56, 56, 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _BrandLockup(
            loadingRotation: loadingRotation,
            isLoading: isLoading,
          ),
          const SizedBox(height: 80),
          const Text(
            '${HoloGlyphs.diamondOutline} COMPANION CLIENT // RESONITE',
            style: TextStyle(
              fontFamily: HoloType.monoFamily,
              fontSize: 11,
              color: HoloColors.cyan,
              letterSpacing: HoloType.ls4,
            ),
          ),
          const SizedBox(height: 14),
          const _Headline(size: 64),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: const Text(
              'Track contacts and sessions, send invites, message friends without putting the headset back on.',
              style: TextStyle(
                fontFamily: HoloType.bodyFamily,
                fontSize: 15,
                color: HoloColors.dim,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 80),
          const _StatusFooter(),
        ],
      ),
    );
  }
}

/// Hex tile + 'RECON' wordmark. Loading state spins the hex on top of the
/// gradient fill so the user sees forward motion while a request is in
/// flight.
class _BrandLockup extends StatelessWidget {
  const _BrandLockup({required this.loadingRotation, required this.isLoading});

  final AnimationController loadingRotation;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    Widget hex = const SizedBox(
      width: 30,
      height: 30,
      child: ClipPath(
        clipper: HexClipper(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [HoloColors.cyan, HoloColors.magenta],
            ),
          ),
        ),
      ),
    );
    if (isLoading) {
      hex = RotationTransition(turns: loadingRotation, child: hex);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        hex,
        const SizedBox(width: 12),
        const Text(
          'RECON',
          style: TextStyle(
            fontFamily: HoloType.displayFamily,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 6,
            color: HoloColors.text,
          ),
        ),
      ],
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontFamily: HoloType.displayFamily,
      fontSize: size,
      fontWeight: FontWeight.w600,
      letterSpacing: -1.5,
      height: 1.05,
      color: HoloColors.text,
    );
    final accent = base.copyWith(
      color: HoloColors.cyan,
      shadows: [
        Shadow(
          color: HoloColors.cyan.withValues(alpha: 0.5),
          blurRadius: 30,
        ),
      ],
    );
    return RichText(
      text: TextSpan(
        style: base,
        children: [
          const TextSpan(text: 'Stay '),
          TextSpan(text: 'linked', style: accent),
          const TextSpan(text: '\nto your\nworlds.'),
        ],
      ),
    );
  }
}

/// Static presence-row stub; not wired to live transport yet.
class _StatusFooter extends StatelessWidget {
  const _StatusFooter();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 20,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _StatusDot(label: 'CLOUDX-API READY'),
        _StatusDot(label: 'SIGNAL-R IDLE'),
        _StatusDot(label: 'ASSET-CDN READY'),
      ],
    );
  }
}

/// Cached so the app-wide rebuild on auth state change does not re-hit
/// the platform channel for the same constant.
class _VersionLabel extends StatefulWidget {
  const _VersionLabel();

  @override
  State<_VersionLabel> createState() => _VersionLabelState();
}

class _VersionLabelState extends State<_VersionLabel> {
  static String? _cachedVersion;

  @override
  void initState() {
    super.initState();
    if (_cachedVersion != null) return;
    PackageInfo.fromPlatform().then((info) {
      if (!mounted) return;
      setState(() {
        _cachedVersion = info.version;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cachedVersion == null) return const SizedBox.shrink();
    return Text(
      'v${_cachedVersion!}',
      style: const TextStyle(
        fontFamily: HoloType.monoFamily,
        fontSize: 10,
        color: HoloColors.faint,
        letterSpacing: HoloType.ls15,
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontFamily: HoloType.monoFamily,
          fontSize: 10,
          color: HoloColors.faint,
          letterSpacing: HoloType.ls15,
        ),
        children: [
          const TextSpan(
            text: '${HoloGlyphs.circle} ',
            style: TextStyle(color: HoloColors.green),
          ),
          TextSpan(text: label),
        ],
      ),
    );
  }
}

/// Decorative nested-hex SVG from holo.jsx:417-426. Three concentric
/// point-up hexagons plus a vertical and two diagonal struts, painted in
/// cyan at half-pixel stroke width. Designed to be wrapped in
/// [Opacity] / [RotationTransition] by the caller.
class _NestedHexPainter extends CustomPainter {
  const _NestedHexPainter();

  static const Color color = HoloColors.cyan;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 200.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5 * scale;

    Path hex(List<Offset> points) {
      final p = Path()..moveTo(points.first.dx * scale, points.first.dy * scale);
      for (var i = 1; i < points.length; i++) {
        p.lineTo(points[i].dx * scale, points[i].dy * scale);
      }
      return p..close();
    }

    canvas
      ..drawPath(
        hex(const [
          Offset(100, 10),
          Offset(180, 55),
          Offset(180, 145),
          Offset(100, 190),
          Offset(20, 145),
          Offset(20, 55),
        ]),
        paint,
      )
      ..drawPath(
        hex(const [
          Offset(100, 30),
          Offset(165, 65),
          Offset(165, 135),
          Offset(100, 170),
          Offset(35, 135),
          Offset(35, 65),
        ]),
        paint,
      )
      ..drawPath(
        hex(const [
          Offset(100, 50),
          Offset(150, 75),
          Offset(150, 125),
          Offset(100, 150),
          Offset(50, 125),
          Offset(50, 75),
        ]),
        paint,
      )
      ..drawLine(
        Offset(100 * scale, 10 * scale),
        Offset(100 * scale, 190 * scale),
        paint,
      )
      ..drawLine(
        Offset(20 * scale, 55 * scale),
        Offset(180 * scale, 145 * scale),
        paint,
      )
      ..drawLine(
        Offset(180 * scale, 55 * scale),
        Offset(20 * scale, 145 * scale),
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant _NestedHexPainter old) => false;
}
