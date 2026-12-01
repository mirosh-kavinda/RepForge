import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'l10n/generated/app_localizations.dart';
import 'theme/rf_scales.dart';

/// Tab shell: Home, Schedule, Library, Progress, Profile (FND-01 AC6). The tabs
/// are at the bottom, or at the side of a wide window (UI-05 AC1).
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _open(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final wide =
        size.width >= RfSize.wideMinWidth &&
        size.height >= RfSize.tabletMinHeight;
    final tabs = [
      (Icons.home_outlined, Icons.home, l10n.tabHome),
      (Icons.calendar_month_outlined, Icons.calendar_month, l10n.tabSchedule),
      (Icons.fitness_center_outlined, Icons.fitness_center, l10n.tabLibrary),
      (Icons.insights_outlined, Icons.insights, l10n.tabProgress),
      (Icons.person_outline, Icons.person, l10n.tabProfile),
    ];
    return Scaffold(
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              scrollable: true,
              labelType: NavigationRailLabelType.all,
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _open,
              destinations: [
                for (final (icon, selected, label) in tabs)
                  NavigationRailDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: Text(label),
                  ),
              ],
            ),
          // Keyed, so the tabs' state survives the rail coming and going (AC4).
          Expanded(
            key: const ValueKey('shell.body'),
            // The Scaffold's own context: above it the keyboard would count twice.
            child: Builder(
              builder: (context) {
                final ltr = Directionality.of(context) == TextDirection.ltr;
                return MediaQuery.removePadding(
                  context: context,
                  removeLeft: wide && ltr,
                  removeRight: wide && !ltr,
                  child: navigationShell,
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _open,
              destinations: [
                for (final (icon, selected, label) in tabs)
                  NavigationDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: label,
                  ),
              ],
            ),
    );
  }
}
