import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/app_state.dart';
import 'theme.dart';
import 'nav.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: MaterialApp.router(
        title: 'EcoTech',
        debugShowCheckedModeBanner: false,
        
        // Theme configuration
        theme: ecoTheme,
        darkTheme: ecoTheme,
        themeMode: ThemeMode.light,

        routerConfig: AppRouter.router,
      ),
    );
  }
}
