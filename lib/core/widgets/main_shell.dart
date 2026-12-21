import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants.dart';
import '../theme.dart';
import 'responsive_layout.dart';
import 'shared_widgets.dart';

/// Shared navigation shell:
/// - Bottom NavigationBar on phones (< 840px)
/// - Clean left NavigationRail sidebar on laptops/tablets (>= 840px)
class AvvareMainShell extends StatelessWidget {
  const AvvareMainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (AvvareBreakpoints.isDesktop(context)) {
      return Scaffold(
        body: Row(
          children: [
            Container(
              width: 240,
              decoration: const BoxDecoration(
                color: AvvareColors.surface,
                border: Border(
                  right: BorderSide(color: AvvareColors.border, width: 1),
                ),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AvvareSpacing.xl,
                        AvvareSpacing.xxl,
                        AvvareSpacing.xl,
                        AvvareSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AvvareConstants.appName,
                            style: AvvareTextStyles.title,
                          ),
                          const SizedBox(height: AvvareSpacing.sm),
                          const AvvareConceptBadge(),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AvvareSpacing.lg,
                      ),
                      child: Divider(),
                    ),
                    const SizedBox(height: AvvareSpacing.lg),
                    _SidebarItem(
                      icon: Icons.home_outlined,
                      selectedIcon: Icons.home_rounded,
                      label: 'Home',
                      selected: navigationShell.currentIndex == 0,
                      onTap: () => _onTap(0),
                    ),
                    _SidebarItem(
                      icon: Icons.history_outlined,
                      selectedIcon: Icons.history_rounded,
                      label: 'History',
                      selected: navigationShell.currentIndex == 1,
                      onTap: () => _onTap(1),
                    ),
                    _SidebarItem(
                      icon: Icons.person_outline_rounded,
                      selectedIcon: Icons.person_rounded,
                      label: 'Profile',
                      selected: navigationShell.currentIndex == 2,
                      onTap: () => _onTap(2),
                    ),
                    const Spacer(),
                    Padding(
                      padding: const EdgeInsets.all(AvvareSpacing.xl),
                      child: Text(
                        AvvareConstants.sampleResultLabel,
                        style: AvvareTextStyles.caption.copyWith(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AvvareColors.border, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onTap,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AvvareSpacing.md,
        vertical: AvvareSpacing.xs,
      ),
      child: Material(
        color: selected ? AvvareColors.surfaceRose : Colors.transparent,
        borderRadius: BorderRadius.circular(AvvareRadius.control),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AvvareRadius.control),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AvvareSpacing.minTapTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AvvareSpacing.lg,
                vertical: AvvareSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(
                    selected ? selectedIcon : icon,
                    size: 22,
                    color: selected
                        ? AvvareColors.primary
                        : AvvareColors.textSecondary,
                  ),
                  const SizedBox(width: AvvareSpacing.md),
                  Expanded(
                    child: Text(
                      label,
                      style: AvvareTextStyles.label.copyWith(
                        color: selected
                            ? AvvareColors.primary
                            : AvvareColors.textSecondary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
