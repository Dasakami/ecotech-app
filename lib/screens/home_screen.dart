import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../data/app_state.dart';
import '../theme.dart';
import '../widgets/eco_card.dart';
import '../widgets/eco_button.dart';
import '../widgets/eco_drawer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser;
    final location = GoRouterState.of(context).uri.path;

    if (user == null) {
      // If not logged in, redirect to register (handled by router redirect ideally, but for now specific UI)
      return Center(
          child: EcoButton(text: 'Войти', onPressed: () => context.go('/register')));
    }

    return Scaffold(
      drawer: EcoDrawer(currentPath: location),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            leading: Builder(
              builder: (context) => IconButton(
                tooltip: 'Меню',
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [EcoColors.primaryDark, EcoColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 24, right: 24, bottom: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: const AssetImage('assets/images/happy_user_avatar_white_1770107929548.jpg'),
                            backgroundColor: Colors.white,
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Привет, ${user.name}!',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Text(
                                'Давай сделаем мир чище',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -30),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // Balance Card
                    EcoCard(
                      child: Column(
                        children: [
                          const Text(
                            'Ваш баланс',
                            style: TextStyle(
                              color: EcoColors.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${user.points} баллов',
                            style: const TextStyle(
                              color: EcoColors.primary,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: EcoButton(
                                  text: 'Магазин',
                                  icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                                  onPressed: () => context.go('/shop'),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: EcoButton(
                                  text: 'Вывести',
                                  isOutlined: true,
                                  icon: const Icon(Icons.account_balance_wallet_outlined, color: EcoColors.primary),
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Функция вывода средств в разработке')),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Quick Action to Scan
                    EcoCard(
                      color: EcoColors.secondary.withValues(alpha: 0.1),
                      onTap: () => context.go('/scan'),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: EcoColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.qr_code_scanner, color: EcoColors.primary, size: 32),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Сдать бутылки',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: EcoColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Сканируйте QR и получайте баллы',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: EcoColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: EcoColors.textSecondary),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'История операций',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: EcoColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    if (state.transactions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text(
                          'История пуста',
                          style: TextStyle(color: EcoColors.textSecondary),
                        ),
                      )
                    else
                      ...state.transactions.map((tx) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: EcoCard(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: tx.isExpense 
                                      ? EcoColors.error.withOpacity(0.1) 
                                      : EcoColors.success.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  tx.isExpense ? Icons.shopping_bag : Icons.recycling,
                                  color: tx.isExpense ? EcoColors.error : EcoColors.success,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${tx.date.day}/${tx.date.month}/${tx.date.year}',
                                      style: const TextStyle(
                                        color: EcoColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${tx.isExpense ? '-' : '+'}${tx.points}',
                                style: TextStyle(
                                  color: tx.isExpense ? EcoColors.error : EcoColors.success,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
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
