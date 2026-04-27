import 'package:flutter/material.dart';
import 'package:recon/theme/holo_theme.dart';
import 'package:recon/widgets/login_screen.dart';

/// Headless preview for the redesigned [LoginScreen]. No auth client, no
/// secure storage, no hive: the screen renders against a stub
/// `MaterialApp` so token / layout / type work can be validated without
/// booting the full provider tree.
///
/// Boot via the alt entry at `lib/main_login_screen_preview.dart`:
///
///     flutter run -d chrome -t lib/main_login_screen_preview.dart
class LoginScreenPreview extends StatelessWidget {
  const LoginScreenPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: HoloTheme.dark(),
      home: const LoginScreen(),
    );
  }
}
