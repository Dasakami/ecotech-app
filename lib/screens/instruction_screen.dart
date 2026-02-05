import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme.dart';
import '../widgets/eco_drawer.dart';

class InstructionScreen extends StatelessWidget {
  const InstructionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return Scaffold(
      drawer: EcoDrawer(currentPath: location),
      appBar: AppBar(title: const Text('Как это работает')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          _StepCard(
            step: 1,
            title: 'Сканируйте QR-код',
            description: 'Найдите QR-код на специальном контейнере для сбора пластика.',
            icon: Icons.qr_code_scanner,
          ),
          SizedBox(height: 16),
          _StepCard(
            step: 2,
            title: 'Укажите количество',
            description: 'Введите количество бутылок, которые вы хотите сдать.',
            icon: Icons.exposure_plus_1,
          ),
          SizedBox(height: 16),
          _StepCard(
            step: 3,
            title: 'Сделайте фото',
            description: 'Сфотографируйте бутылки на фоне контейнера для подтверждения.',
            icon: Icons.camera_alt_outlined,
          ),
          SizedBox(height: 16),
          _StepCard(
            step: 4,
            title: 'Получите баллы',
            description: 'Баллы будут начислены автоматически. Обменивайте их на товары!',
            icon: Icons.card_giftcard,
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final int step;
  final String title;
  final String description;
  final IconData icon;

  const _StepCard({
    required this.step,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: EcoColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$step',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: EcoColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 20, color: EcoColors.textSecondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: EcoColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: EcoColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
