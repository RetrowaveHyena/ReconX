import 'package:flutter/material.dart';
import 'package:recon/theme/holo_theme.dart';
import 'package:recon/widgets/holo/_gallery.dart';

/// Alt entry point that renders only the Holo widget gallery, skipping
/// the usual app boot (auth, hub, hive, background_downloader isolates).
/// Useful for eyeballing the reusable Holo primitives in isolation.
///
///     flutter run -d chrome -t lib/main_holo_widgets_preview.dart
///
/// Or against a headless web server when grabbing screenshots:
///
///     flutter run -d web-server --web-port 23459 -t lib/main_holo_widgets_preview.dart
void main() {
  runApp(
    MaterialApp(
      title: 'ReCon - Holo widgets preview',
      debugShowCheckedModeBanner: false,
      theme: HoloTheme.dark(),
      home: const HoloWidgetGallery(),
    ),
  );
}
