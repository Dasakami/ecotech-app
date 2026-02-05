import 'package:ecotech/data/app_state.dart';
import 'package:ecotech/theme.dart';
import 'package:ecotech/widgets/eco_card.dart';
import 'package:ecotech/widgets/eco_drawer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _haptics = true;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final state = context.watch<AppState>();
    final user = state.currentUser;

    return Scaffold(
      drawer: EcoDrawer(currentPath: location),
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          EcoCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(radius: 24, backgroundImage: AssetImage('assets/images/happy_user_avatar_white_1770107929548.jpg')),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'Гость', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(user?.email ?? 'Войдите, чтобы копить баллы', style: const TextStyle(color: EcoColors.textSecondary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: EcoColors.primary.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(999)),
                  child: Text('${user?.points ?? 0} баллов', style: const TextStyle(color: EcoColors.primary, fontWeight: FontWeight.w800)),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),
          EcoCard(
            child: Column(
              children: [
                SwitchListTile(
                  value: _notifications,
                  onChanged: (v) => setState(() => _notifications = v),
                  title: const Text('Уведомления'),
                  subtitle: const Text('Напоминания и новости проекта'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _haptics,
                  onChanged: (v) => setState(() => _haptics = v),
                  title: const Text('Тактильная отдача'),
                  subtitle: const Text('Небольшая вибрация при действиях'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          EcoCard(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(state.isAdmin ? Icons.admin_panel_settings : Icons.admin_panel_settings_outlined, color: EcoColors.primary),
                  title: const Text('Админ-панель'),
                  subtitle: Text(state.isAdmin ? 'Вы вошли как админ' : 'Войти как админ'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/admin'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: EcoColors.error),
                  title: const Text('Сбросить демо-данные'),
                  subtitle: const Text('Очистить локальное состояние'),
                  onTap: () async {
                    try {
                      await context.read<AppState>().adminLogout();
                      context.read<AppState>().logout();
                      if (context.mounted) context.go('/register');
                    } catch (e) {
                      debugPrint('Reset failed: $e');
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
