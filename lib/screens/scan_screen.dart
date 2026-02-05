import 'package:ecotech/data/app_state.dart';
import 'package:ecotech/data/models.dart';
import 'package:ecotech/theme.dart';
import 'package:ecotech/widgets/eco_button.dart';
import 'package:ecotech/widgets/eco_textfield.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final _bottlesController = TextEditingController();
  final _scannerController = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
  final _picker = ImagePicker();

  EcoBin? _bin;
  String? _rawQr;
  XFile? _photo;
  bool _submitting = false;
  bool _locked = false;

  @override
  void dispose() {
    _bottlesController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _bin = null;
      _rawQr = null;
      _photo = null;
      _submitting = false;
      _locked = false;
      _bottlesController.clear();
    });
    _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    final isReady = _bin != null;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: MobileScanner(
              controller: _scannerController,
              onDetect: (capture) {
                if (_locked) return;

                final barcodes = capture.barcodes;
                final raw = barcodes.isEmpty ? null : barcodes.first.rawValue;
                if (raw == null || raw.isEmpty) return;

                final bin = context.read<AppState>().findBinByQr(raw);
                setState(() {
                  _locked = true;
                  _rawQr = raw;
                  _bin = bin;
                });
                _scannerController.stop();

                if (bin == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('QR не распознан. Попробуйте ещё раз.')));
                }
              },
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Назад',
                    onPressed: () => context.go('/'),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  const Expanded(
                    child: Text('Сканирование QR', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    tooltip: 'Заново',
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),

          Center(
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: EcoColors.accent, width: 2),
                ),
              ),
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: EcoColors.primary.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(14)),
                          child: Icon(isReady ? Icons.check_circle : Icons.qr_code_scanner, color: isReady ? EcoColors.success : EcoColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(isReady ? 'Бак найден' : 'Наведите камеру на QR', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text(
                                isReady
                                    ? (_bin?.title ?? '')
                                    : (_rawQr == null ? 'Сканирование...' : 'QR не распознан'),
                                style: const TextStyle(color: EcoColors.textSecondary),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    EcoTextField(
                      label: 'Количество бутылок',
                      hint: 'Например: 5',
                      controller: _bottlesController,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.exposure_plus_1, color: EcoColors.primary),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: !isReady
                                ? null
                                : () async {
                                    try {
                                      final file = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                                      if (file == null) return;
                                      if (!mounted) return;
                                      setState(() => _photo = file);
                                    } catch (e) {
                                      debugPrint('Pick image failed: $e');
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось открыть камеру')));
                                      }
                                    }
                                  },
                            icon: Icon(_photo == null ? Icons.camera_alt_outlined : Icons.photo, color: isReady ? EcoColors.primary : EcoColors.textSecondary),
                            label: Text(_photo == null ? 'Сделать фото' : 'Фото добавлено', style: TextStyle(color: isReady ? EcoColors.primary : EcoColors.textSecondary)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: EcoButton(
                            text: _submitting ? '...' : 'Начислить баллы',
                            icon: const Icon(Icons.star, color: Colors.white),
                            onPressed: (!isReady || _submitting)
                                ? null
                                : () async {
                                    final bottles = int.tryParse(_bottlesController.text);
                                    if (bottles == null || bottles <= 0) {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Введите корректное количество')));
                                      return;
                                    }
                                    if (_photo == null) {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Сначала сделайте фото для подтверждения')));
                                      return;
                                    }

                                    setState(() => _submitting = true);
                                    try {
                                      await context.read<AppState>().addPoints(bottles, bin: _bin, photoPath: _photo?.path);
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Готово! Начислено ${bottles * 10} баллов')));
                                      context.go('/');
                                    } catch (e) {
                                      debugPrint('Add points failed: $e');
                                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ошибка начисления')));
                                    } finally {
                                      if (mounted) setState(() => _submitting = false);
                                    }
                                  },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Баллы начисляются после подтверждения фото. Сейчас это демо-логика (без сервера).',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: EcoColors.textSecondary, height: 1.3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
