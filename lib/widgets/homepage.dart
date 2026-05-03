import 'package:flutter/material.dart';
import 'package:recon/theme/holo_paint.dart';
import 'package:recon/widgets/friends/friends_list.dart';
import 'package:recon/widgets/friends/friends_list_app_bar.dart';
import 'package:recon/widgets/holo/holo_app_bar.dart';
import 'package:recon/widgets/holo/holo_bottom_nav.dart';
import 'package:recon/widgets/inventory/inventory_browser.dart';
import 'package:recon/widgets/inventory/inventory_browser_app_bar.dart';
import 'package:recon/widgets/sessions/session_list.dart';
import 'package:recon/widgets/sessions/session_list_app_bar.dart';
import 'package:recon/widgets/worlds/world_list.dart';
import 'package:recon/widgets/worlds/world_list_app_bar.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // Three- or four-letter codes per holo.jsx:554. CHAT keeps four chars
  // because the existing label was "Chat" and dropping a letter to fit
  // the source's three-char convention would obscure it.
  static const _tabs = <String>['CHAT', 'SES', 'WLD', 'INV'];

  late final List<Widget> _appBars = [
    const FriendsListAppBar(),
    const SessionListAppBar(),
    WorldListAppBar(
      onQueryChanged: ({
        required needle,
        required sortDirection,
        required sortParameter,
      }) {
        _worldListKey.currentState?.changeQuery(
          needle: needle,
          sortDirection: sortDirection,
          sortParameter: sortParameter,
        );
      },
    ),
    const InventoryBrowserAppBar(),
  ];
  final PageController _pageController = PageController();
  final _worldListKey = GlobalKey<WorldListState>();

  int _selectedPage = 0;

  void _onTabSelected(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
    setState(() {
      _selectedPage = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(HoloAppBar.barHeight),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _appBars[_selectedPage],
        ),
      ),
      body: HoloBackground(
        child: Stack(
          children: [
            PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                const FriendsList(),
                const SessionList(),
                WorldList(key: _worldListKey),
                const InventoryBrowser(),
              ],
            ),
            // Bottom-left version chip. `extendBody: true` plus the
            // bottom nav height plus a small visual buffer keeps the
            // chip from sliding under the nav bar.
            const Positioned(
              left: 18,
              bottom: kBottomNavigationBarHeight + 10,
              child: HoloVersionLabel(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: HoloBottomNav(
        tabs: _tabs,
        selectedIndex: _selectedPage,
        onSelect: _onTabSelected,
      ),
    );
  }
}
