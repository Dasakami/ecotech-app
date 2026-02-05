import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../data/app_state.dart';
import '../theme.dart';
import '../widgets/eco_button.dart';
import '../widgets/eco_textfield.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _redirectChecked = false;

  @override
  Widget build(BuildContext context) {
    // Auto-redirect if logged in
    final state = context.watch<AppState>();
    if (state.currentUser != null && !_redirectChecked) {
       // Schedule the navigation to happen after build
       WidgetsBinding.instance.addPostFrameCallback((_) {
         if (mounted) context.go('/');
       });
       _redirectChecked = true;
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/blurred_plastic_bottles_background_green_white_1770107926265.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.3),
                    Colors.white.withOpacity(0.9),
                  ],
                ),
              ),
            ),
          ),
          // Content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.eco, size: 80, color: EcoColors.primary),
                  const SizedBox(height: 16),
                  Text(
                    'EcoTech',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: EcoColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Спасем планету вместе',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: EcoColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 40),
                  EcoTextField(
                    label: 'Имя',
                    hint: 'Введите ваше имя',
                    controller: _nameController,
                    prefixIcon: const Icon(Icons.person_outline, color: EcoColors.primary),
                  ),
                  const SizedBox(height: 16),
                  EcoTextField(
                    label: 'Email',
                    hint: 'example@email.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(Icons.email_outlined, color: EcoColors.primary),
                  ),
                  const SizedBox(height: 16),
                  EcoTextField(
                    label: 'Пароль',
                    hint: '••••••••',
                    isPassword: true,
                    controller: _passwordController,
                    prefixIcon: const Icon(Icons.lock_outline, color: EcoColors.primary),
                  ),
                  const SizedBox(height: 16),
                  EcoTextField(
                    label: 'Подтвердите пароль',
                    hint: '••••••••',
                    isPassword: true,
                    controller: _confirmPasswordController,
                    prefixIcon: const Icon(Icons.lock_outline, color: EcoColors.primary),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: state.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : EcoButton(
                            text: 'Зарегистрироваться',
                            onPressed: () async {
                              if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Заполните все поля')),
                                  );
                                  return;
                              }
                              // Trigger registration. State update will cause rebuild and redirect.
                              await state.register(
                                _nameController.text,
                                _emailController.text,
                                _passwordController.text,
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                        // Mock login for demo if needed, or just let them register again
                        // For this demo, register is the only flow requested
                    }, 
                    child: const Text('Уже есть аккаунт? Войти', style: TextStyle(color: EcoColors.primary)),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
