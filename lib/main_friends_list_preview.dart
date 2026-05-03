import 'package:flutter/material.dart';
import 'package:recon/dev/friends_list_preview.dart';
import 'package:recon/theme/holo_theme.dart';

/// Alt entry point that renders only the redesigned contacts pane (CHAT
/// tab body) over a fake roster. Skips the usual app boot (auth, hub,
/// hive, background_downloader isolates) so the layout can be screenshot
/// without a live Resonite session.
///
///     flutter run -d chrome -t lib/main_friends_list_preview.dart
///
/// Or against a headless web server when grabbing screenshots:
///
///     flutter run -d web-server --web-port 23461 -t lib/main_friends_list_preview.dart
void main() {
  runApp(
    MaterialApp(
      title: 'ReCon - Friends list preview',
      debugShowCheckedModeBanner: false,
      theme: HoloTheme.dark(),
      home: const FriendsListPreview(),
    ),
  );
}
