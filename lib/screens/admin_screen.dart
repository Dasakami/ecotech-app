import 'package:ecotech/data/app_state.dart';
import 'package:ecotech/data/models.dart';
import 'package:ecotech/theme.dart';
import 'package:ecotech/widgets/eco_button.dart';
import 'package:ecotech/widgets/eco_card.dart';
import 'package:ecotech/widgets/eco_drawer.dart';
import 'package:ecotech/widgets/eco_textfield.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _loginController = TextEditingController(text: 'Admin');
  final _passwordController = TextEditingController();

  bool _creating = false;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final state = context.watch<AppState>();

    return Scaffold(
      drawer: EcoDrawer(currentPath: location),
      appBar: AppBar(
        title: const Text('Админ-панель'),
        actions: [
          if (state.isAdmin)
            TextButton.icon(
              onPressed: () async {
                await context.read<AppState>().adminLogout();
                if (context.mounted) setState(() {});
              },
              icon: const Icon(Icons.logout, color: EcoColors.primary),
              label: const Text('Выйти', style: TextStyle(color: EcoColors.primary)),
            ),
        ],
      ),
      body: state.isAdmin ? _AdminBody(onCreateAt: _createAt) : _LoginBody(loginController: _loginController, passwordController: _passwordController),
    );
  }

  Future<void> _createAt(LatLng point) async {
    if (_creating) return;
    setState(() => _creating = true);

    try {
      final title = await _askForTitle(point);
      if (title == null || title.trim().isEmpty) return;

      final created = await context.read<AppState>().createBin(title: title.trim(), lat: point.latitude, lng: point.longitude);
      if (!mounted) return;
      _showQrDialog(created);
    } catch (e) {
      debugPrint('Create bin failed: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось создать бак')));
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<String?> _askForTitle(LatLng point) async {
    final controller = TextEditingController();
    final res = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: EcoColors.surface,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Новый бак', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Координаты: ${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}', style: const TextStyle(color: EcoColors.textSecondary)),
                const SizedBox(height: 16),
                EcoTextField(label: 'Название', hint: 'Например: Бак у школы', controller: controller, prefixIcon: const Icon(Icons.edit_location_alt_outlined, color: EcoColors.primary)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Отмена'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(controller.text),
                        child: const Text('Создать'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    controller.dispose();
    return res;
  }

  void _showQrDialog(EcoBin bin) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: EcoColors.surface,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('QR для печати', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(bin.title, textAlign: TextAlign.center, style: const TextStyle(color: EcoColors.textSecondary)),
                const SizedBox(height: 16),
                DecoratedBox(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: QrImageView(data: bin.qrPayload, size: 220, backgroundColor: Colors.white),
                  ),
                ),
                const SizedBox(height: 12),
                SelectableText(bin.qrPayload, style: const TextStyle(color: EcoColors.textSecondary, fontSize: 12), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text('Готово', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LoginBody extends StatefulWidget {
  final TextEditingController loginController;
  final TextEditingController passwordController;

  const _LoginBody({required this.loginController, required this.passwordController});

  @override
  State<_LoginBody> createState() => _LoginBodyState();
}

class _LoginBodyState extends State<_LoginBody> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: EcoCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Вход администратора', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('Демо-доступ (локально, без сервера).', style: TextStyle(color: EcoColors.textSecondary)),
                const SizedBox(height: 16),
                EcoTextField(label: 'Логин', hint: 'Admin', controller: widget.loginController, prefixIcon: const Icon(Icons.person, color: EcoColors.primary)),
                const SizedBox(height: 12),
                EcoTextField(label: 'Пароль', hint: 'h72ivh-19', controller: widget.passwordController, isPassword: true, prefixIcon: const Icon(Icons.lock_outline, color: EcoColors.primary)),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : EcoButton(
                          text: 'Войти',
                          icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
                          onPressed: () async {
                            setState(() => _loading = true);
                            try {
                              final ok = await state.adminLogin(login: widget.loginController.text.trim(), password: widget.passwordController.text);
                              if (!context.mounted) return;
                              if (!ok) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Неверный логин или пароль')));
                              }
                            } catch (e) {
                              debugPrint('Admin login failed: $e');
                            } finally {
                              if (mounted) setState(() => _loading = false);
                            }
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminBody extends StatelessWidget {
  final void Function(LatLng point) onCreateAt;

  const _AdminBody({required this.onCreateAt});

  @override
  Widget build(BuildContext context) {
    final bins = context.watch<AppState>().bins;
    final center = bins.isNotEmpty ? LatLng(bins.first.lat, bins.first.lng) : const LatLng(43.2389, 76.8897);

    return Column(
      children: [
        Expanded(
          flex: 6,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: center,
              initialZoom: 13,
              onTap: (_, point) => onCreateAt(point),
            ),
            children: [
              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'ecotech'),
              MarkerLayer(
                markers: [
                  for (final b in bins)
                    Marker(
                      point: LatLng(b.lat, b.lng),
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(color: EcoColors.primary.withValues(alpha: 0.14), shape: BoxShape.circle, border: Border.all(color: EcoColors.primary.withValues(alpha: 0.35))),
                        child: const Center(child: Icon(Icons.qr_code_2, color: EcoColors.primary, size: 22)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          flex: 5,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: bins.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return EcoCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: EcoColors.secondary.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.add_location_alt_outlined, color: EcoColors.primary),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Тапните по карте, чтобы создать бак и получить QR для печати.',
                          style: TextStyle(color: EcoColors.textSecondary, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final b = bins[index - 1];
              return EcoCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: QrImageView(data: b.qrPayload, size: 56, backgroundColor: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text('${b.lat.toStringAsFixed(5)}, ${b.lng.toStringAsFixed(5)}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: EcoColors.textSecondary)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Открыть QR',
                      onPressed: () => showDialog(
                        context: context,
                        builder: (context) {
                          return Dialog(
                            backgroundColor: EcoColors.surface,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(b.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800), textAlign: TextAlign.center),
                                  const SizedBox(height: 12),
                                  DecoratedBox(
                                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: QrImageView(data: b.qrPayload, size: 220, backgroundColor: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  SelectableText(b.qrPayload, style: const TextStyle(color: EcoColors.textSecondary, fontSize: 12), textAlign: TextAlign.center),
                                  const SizedBox(height: 16),
                                  SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Закрыть'))),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      icon: const Icon(Icons.open_in_new, color: EcoColors.primary),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
