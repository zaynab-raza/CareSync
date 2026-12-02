import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';

/// Floating bottom navigation from Penpot `bottom-nav`:
/// 354x62 white pill, 26px radius, navy shadow, icon above label.
class CareSyncNavBar extends StatelessWidget {
  const CareSyncNavBar({super.key, required this.currentIndex, this.onTap});

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const _items = [
    _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.medication_outlined, activeIcon: Icons.medication_rounded, label: 'Medicines'),
    _NavItem(icon: Icons.folder_outlined, activeIcon: Icons.folder_rounded, label: 'Records'),
    _NavItem(icon: Icons.explore_outlined, activeIcon: Icons.explore_rounded, label: 'Explore'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      left: false,
      right: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(18, 8, 18, 10),
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: CareSyncColors.surface,
          borderRadius: BorderRadius.circular(CareSyncRadius.nav),
          boxShadow: CareSyncShadow.nav,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (var i = 0; i < _items.length; i++)
              Flexible(
                child: _NavTile(
                  item: _items[i],
                  active: i == currentIndex,
                  onTap: onTap == null ? null : () => onTap!(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item, required this.active, this.onTap});

  final _NavItem item;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: active ? 63 : 58,
        height: 54,
        decoration: BoxDecoration(
          color: active ? CareSyncColors.pale : Colors.transparent,
          borderRadius: BorderRadius.circular(CareSyncRadius.pill),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? item.activeIcon : item.icon,
              size: 19,
              color: active ? CareSyncColors.ink : CareSyncColors.inkMuted,
            ),
            const SizedBox(height: 5),
            Flexible(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (active
                        ? CareSyncTypography.navLabelActive
                        : CareSyncTypography.navLabel)
                    .copyWith(fontSize: 9.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.activeIcon, required this.label});

  final IconData icon;
  final IconData activeIcon;
  final String label;
}
