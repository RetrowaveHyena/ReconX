import 'package:flutter/material.dart';
import 'package:recon/theme/holo_tokens.dart';

/// Holo mobile tab strip.
///
/// Mirrors the mobile bottom nav at
/// `.design-source/recon-v2/project/variants/holo.jsx` lines 553 to 560.
/// Translucent navy fill, hairline divider on top, and a 1px cyan glow
/// line at the TOP edge of the active tab (not the bottom; the source's
/// `position: absolute; top: 0` puts the indicator above the label so the
/// active tab reads as "current floor").
///
/// Each tab is an all-caps mono label in [HoloType.monoFamily] tracked
/// at [HoloType.ls2]. Active tabs flip to cyan + 700 weight.
///
/// This is a custom widget rather than a restyled Material `NavigationBar`
/// because the indicator semantics differ: Material's indicator is a pill
/// behind the icon, Holo's is a glowing top edge with no icon at all.
class HoloBottomNav extends StatelessWidget {
  const HoloBottomNav({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelect,
  });

  /// Three- to four-letter all-caps tab codes (e.g. `['CHAT', 'SES']`).
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const double height = 52;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color.fromRGBO(6, 8, 13, 0.6),
        border: Border(top: BorderSide(color: HoloColors.line)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: _HoloBottomNavTab(
                    label: tabs[i],
                    active: i == selectedIndex,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoloBottomNavTab extends StatelessWidget {
  const _HoloBottomNavTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: HoloColors.cyan.withValues(alpha: 0.08),
        highlightColor: HoloColors.cyan.withValues(alpha: 0.06),
        child: Stack(
          children: [
            if (active)
              const Align(
                alignment: Alignment.topCenter,
                child: FractionallySizedBox(
                  widthFactor: 0.4,
                  child: SizedBox(
                    height: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: HoloColors.cyan,
                        boxShadow: [
                          BoxShadow(color: HoloColors.cyan, blurRadius: 6),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Center(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: HoloType.monoFamily,
                  fontSize: 10,
                  letterSpacing: HoloType.ls2,
                  color: active ? HoloColors.cyan : HoloColors.dim,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
