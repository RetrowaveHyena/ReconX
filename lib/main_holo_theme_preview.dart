import 'package:flutter/material.dart';
import 'package:recon/dev/holo_theme_preview.dart';
import 'package:recon/theme/holo_theme.dart';

/// Alt entry point that renders only the Holo theme preview canvas,
/// skipping the usual app boot (auth, hub, hive, background_downloader
/// isolates). Useful for eyeballing the wired-up [ThemeData] without
/// touching the real app shell.
///
///     flutter run -d chrome -t lib/main_holo_theme_preview.dart
///
/// Or against a headless web server when grabbing screenshots:
///
///     flutter run -d web-server --web-port 23458 -t lib/main_holo_theme_preview.dart
void main() {
  runApp(
    MaterialApp(
      title: 'ReCon - Holo theme preview',
      debugShowCheckedModeBanner: false,
      theme: HoloTheme.dark(),
      home: const HoloThemePreview(),
    ),
  );
}
