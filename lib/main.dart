import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'services/game_state.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => GameState(),
      child: const CricketManagerApp(),
    ),
  );
}

class CricketManagerApp extends StatelessWidget {
  const CricketManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cricket Manager',
      debugShowCheckedModeBanner: false,
      theme: CricketTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
