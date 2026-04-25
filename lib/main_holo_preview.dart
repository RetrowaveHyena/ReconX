import 'package:flutter/material.dart';
import 'package:recon/dev/holo_preview.dart';

/// Alt entry point that renders only the Holo preview canvas, skipping the
/// usual app boot (auth, hub, hive). Useful for eyeballing tokens and
/// fonts without logging in.
///
///     flutter run -d chrome -t lib/main_holo_preview.dart
///
/// Or against a headless web server when grabbing screenshots:
///
///     flutter run -d web-server --web-port 12345 -t lib/main_holo_preview.dart
void main() {
  runApp(
    const MaterialApp(
      title: 'ReCon - Holo preview',
      debugShowCheckedModeBanner: false,
      home: HoloPreview(),
    ),
  );
}
