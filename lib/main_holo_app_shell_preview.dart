import 'package:flutter/material.dart';
import 'package:recon/dev/holo_app_shell_preview.dart';
import 'package:recon/theme/holo_theme.dart';

/// Alt entry point that renders only the global Holo app shell
/// (`HoloAppBar` + `HoloBottomNav` over `HoloBackground`), skipping the
/// usual app boot (auth, hub, hive, background_downloader isolates).
/// Useful for screenshotting the chrome in isolation.
///
///     flutter run -d chrome -t lib/main_holo_app_shell_preview.dart
///
/// Or against a headless web server when grabbing screenshots:
///
///     flutter run -d web-server --web-port 23460 -t lib/main_holo_app_shell_preview.dart
void main() {
  runApp(
    MaterialApp(
      title: 'ReCon - Holo app shell preview',
      debugShowCheckedModeBanner: false,
      theme: HoloTheme.dark(),
      home: const HoloAppShellPreview(),
    ),
  );
}
