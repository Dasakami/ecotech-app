import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final showBottomNav = !(location.startsWith('/scan') || location.startsWith('/admin'));
    final bottomPadding = showBottomNav ? 86.0 : 0.0;
    return Scaffold(
      body: Padding(padding: EdgeInsets.only(bottom: bottomPadding), child: child),
      bottomNavigationBar: showBottomNav
          ? Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: NavigationBar(
                height: 70,
                elevation: 0,
                backgroundColor: Colors.transparent,
                indicatorColor: EcoColors.primary.withValues(alpha: 0.15),
                selectedIndex: _calculateSelectedIndex(context),
                onDestinationSelected: (index) => _onItemTapped(index, context),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home, color: EcoColors.primary),
                    label: 'Главная',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.qr_code_scanner),
                    selectedIcon: Icon(Icons.qr_code_scanner, color: EcoColors.primary),
                    label: 'Скан',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.shopping_bag_outlined),
                    selectedIcon: Icon(Icons.shopping_bag, color: EcoColors.primary),
                    label: 'Магазин',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.info_outline),
                    selectedIcon: Icon(Icons.info, color: EcoColors.primary),
                    label: 'Инфо',
                  ),
                ],
              ),
            )
          : null,
    );
  }

  static int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/scan')) return 1;
    if (location.startsWith('/shop')) return 2;
    if (location.startsWith('/instruction')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/scan');
        break;
      case 2:
        context.go('/shop');
        break;
      case 3:
        context.go('/instruction');
        break;
    }
  }
}
