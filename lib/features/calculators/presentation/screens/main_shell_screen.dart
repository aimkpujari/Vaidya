import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/liquid_floating_nav_bar.dart';

/// Root shell providing the 5 primary navigation destinations with the smooth
/// animated Bubble Floating Bar and directional tab transitions.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  static const List<LiquidNavDestination> _destinations = [
    LiquidNavDestination(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Home',
    ),
    LiquidNavDestination(
      icon: Icons.calculate_outlined,
      selectedIcon: Icons.calculate_rounded,
      label: 'Calculators',
    ),
    LiquidNavDestination(
      icon: Icons.bookmark_border_rounded,
      selectedIcon: Icons.bookmark_rounded,
      label: 'Favourites',
    ),
    LiquidNavDestination(
      icon: Icons.history_rounded,
      selectedIcon: Icons.history_rounded,
      label: 'History',
    ),
    LiquidNavDestination(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      label: 'Settings',
    ),
  ];

  int _previousIndex = 0;

  @override
  void didUpdateWidget(covariant MainShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.navigationShell.currentIndex;
    if (next != oldWidget.navigationShell.currentIndex) {
      _previousIndex = oldWidget.navigationShell.currentIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;
    final slideSign = currentIndex >= _previousIndex ? 1.0 : -1.0;

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentIndex != 0) {
          setState(() => _previousIndex = currentIndex);
          widget.navigationShell.goBranch(0);
        }
      },
      child: Scaffold(
        extendBody: true,
        body: TweenAnimationBuilder<double>(
          key: ValueKey<int>(currentIndex),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: 0.55 + 0.45 * value,
              child: Transform.translate(
                offset: Offset((1.0 - value) * 14.0 * slideSign, 0),
                child: Transform.scale(
                  scale: 0.985 + 0.015 * value,
                  child: child,
                ),
              ),
            );
          },
          child: widget.navigationShell,
        ),
        bottomNavigationBar: LiquidFloatingNavBar(
          selectedIndex: currentIndex,
          destinations: _destinations,
          onDestinationSelected: (index) {
            if (index != currentIndex) {
              setState(() => _previousIndex = currentIndex);
            }
            widget.navigationShell.goBranch(
              index,
              initialLocation: index == widget.navigationShell.currentIndex,
            );
          },
        ),
      ),
    );
  }
}
