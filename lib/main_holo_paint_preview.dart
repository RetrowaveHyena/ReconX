import 'package:flutter/material.dart';
import 'package:recon/dev/holo_paint_preview.dart';

/// Alt entry point that renders the Holo paint preview canvas only,
/// skipping the usual app boot (auth, hub, hive).
///
///     flutter run -d chrome -t lib/main_holo_paint_preview.dart
///
/// Or against a headless web server when grabbing screenshots:
///
///     flutter run -d web-server --web-port 12345 -t lib/main_holo_paint_preview.dart
void main() {
  runApp(
    const MaterialApp(
      title: 'ReCon - Holo paint preview',
      debugShowCheckedModeBanner: false,
      home: HoloPaintPreview(),
    ),
  );
}
