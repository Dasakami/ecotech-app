import 'package:ecotech/data/app_state.dart';
import 'package:ecotech/data/models.dart';
import 'package:ecotech/theme.dart';
import 'package:ecotech/widgets/eco_card.dart';
import 'package:ecotech/widgets/eco_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class FindBinScreen extends StatelessWidget {
  const FindBinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final bins = context.watch<AppState>().bins;

    final center = bins.isNotEmpty ? LatLng(bins.first.lat, bins.first.lng) : const LatLng(43.2389, 76.8897);

    return Scaffold(
      drawer: EcoDrawer(currentPath: location),
      appBar: AppBar(title: const Text('Найти бак'), actions: [IconButton(tooltip: 'Сканировать QR', onPressed: () => context.go('/scan'), icon: const Icon(Icons.qr_code_scanner, color: EcoColors.textPrimary))]),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: 13,
                onTap: (_, p) => _openBinsSheet(context, p),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'ecotech',
                ),
                MarkerLayer(
                  markers: [
                    for (final b in bins)
                      Marker(
                        point: LatLng(b.lat, b.lng),
                        width: 44,
                        height: 44,
                        child: GestureDetector(
                          onTap: () => _openBinDetails(context, b),
                          child: Container(
                            decoration: BoxDecoration(
                              color: EcoColors.primary.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                              border: Border.all(color: EcoColors.primary.withValues(alpha: 0.35)),
                            ),
                            child: const Center(child: Icon(Icons.delete_outline, color: EcoColors.primary, size: 22)),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: EcoCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: EcoColors.primary.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.touch_app_outlined, color: EcoColors.primary),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Нажмите на маркер бака, чтобы увидеть детали.\nИли нажмите на карту, чтобы открыть список.',
                      style: TextStyle(color: EcoColors.textSecondary, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openBinsSheet(BuildContext context, LatLng tapped) {
    final bins = context.read<AppState>().bins;
    if (bins.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Пока нет баков.')));
      return;
    }

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: EcoColors.surface,
      builder: (context) {
        return SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: bins.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final b = bins[index];
              return EcoCard(
                onTap: () {
                  context.pop();
                  _openBinDetails(context, b);
                },
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: EcoColors.secondary.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.location_on_outlined, color: EcoColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('${b.lat.toStringAsFixed(5)}, ${b.lng.toStringAsFixed(5)}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: EcoColors.textSecondary)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: EcoColors.textSecondary),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _openBinDetails(BuildContext context, EcoBin b) {
    showModalBottomSheet(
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
                Text(b.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('Координаты: ${b.lat.toStringAsFixed(5)}, ${b.lng.toStringAsFixed(5)}', style: const TextStyle(color: EcoColors.textSecondary)),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    context.pop();
                    context.go('/scan');
                  },
                  icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                  label: const Text('Сканировать QR этого бака', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
