import 'package:flutter/material.dart';
import 'package:recon/widgets/holo/holo_app_bar.dart';

class SettingsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SettingsAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return const HoloAppBar();
  }
}
