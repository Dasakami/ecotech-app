import 'package:ecotech/data/app_state.dart';
import 'package:ecotech/theme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class EcoDrawer extends StatelessWidget {
  final String currentPath;

  const EcoDrawer({super.key, required this.currentPath});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;

    return Drawer(
      backgroundColor: EcoColors.surface,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundImage: AssetImage('assets/images/happy_user_avatar_white_1770107929548.jpg'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? 'Гость', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(user == null ? 'Войдите, чтобы копить баллы' : '${user.points} баллов', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: EcoColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _DrawerItem(
                    currentPath: currentPath,
                    label: 'Главная',
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home,
                    route: '/',
                  ),
                  _DrawerItem(
                    currentPath: currentPath,
                    label: 'Найти бак',
                    icon: Icons.map_outlined,
                    selectedIcon: Icons.map,
                    route: '/find-bin',
                  ),
                  _DrawerItem(
                    currentPath: currentPath,
                    label: 'Сканировать',
                    icon: Icons.qr_code_scanner,
                    selectedIcon: Icons.qr_code_scanner,
                    route: '/scan',
                  ),
                  _DrawerItem(
                    currentPath: currentPath,
                    label: 'Магазин',
                    icon: Icons.shopping_bag_outlined,
                    selectedIcon: Icons.shopping_bag,
                    route: '/shop',
                  ),
                  _DrawerItem(
                    currentPath: currentPath,
                    label: 'Как это работает',
                    icon: Icons.info_outline,
                    selectedIcon: Icons.info,
                    route: '/instruction',
                  ),
                  _DrawerItem(
                    currentPath: currentPath,
                    label: 'Настройки',
                    icon: Icons.settings_outlined,
                    selectedIcon: Icons.settings,
                    route: '/settings',
                  ),
                  const Divider(height: 1),
                  _DrawerItem(
                    currentPath: currentPath,
                    label: 'Админ-панель',
                    icon: Icons.admin_panel_settings_outlined,
                    selectedIcon: Icons.admin_panel_settings,
                    route: '/admin',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: user == null
                      ? () {
                          context.pop();
                          context.go('/register');
                        }
                      : () {
                          context.read<AppState>().logout();
                          context.pop();
                          context.go('/register');
                        },
                  icon: Icon(user == null ? Icons.login : Icons.logout, color: EcoColors.primary),
                  label: Text(user == null ? 'Войти' : 'Выйти', style: const TextStyle(color: EcoColors.primary)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final String currentPath;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;

  const _DrawerItem({required this.currentPath, required this.label, required this.icon, required this.selectedIcon, required this.route});

  @override
  Widget build(BuildContext context) {
    final selected = currentPath == route || (route != '/' && currentPath.startsWith(route));
    return ListTile(
      leading: Icon(selected ? selectedIcon : icon, color: selected ? EcoColors.primary : EcoColors.textSecondary),
      title: Text(label, style: TextStyle(color: selected ? EcoColors.primary : EcoColors.textPrimary, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
      onTap: () {
        context.pop();
        context.go(route);
      },
    );
  }
}
