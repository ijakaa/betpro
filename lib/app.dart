import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/matches_provider.dart';
import 'screens/home_screen.dart';

const _ink = Color(0xFF101A2D);
const _green = Color(0xFF18B981);

class BetproApp extends StatefulWidget {
  const BetproApp({super.key});

  @override
  State<BetproApp> createState() => _BetproAppState();
}

class _BetproAppState extends State<BetproApp> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initialize();
    });
  }

  Future<void> _initialize() async {
    await Future.wait([
      context.read<MatchesProvider>().loadMatches(),
      context.read<AuthProvider>().restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 1100)),
    ]);
    if (mounted) setState(() => _showSplash = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '247SureBets',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: _green,
          primary: _green,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF5F7FA),
          foregroundColor: _ink,
          elevation: 0,
          centerTitle: false,
        ),
        fontFamily: 'Roboto',
      ),
      home: _showSplash ? const _SplashScreen() : const HomeScreen(),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: _ink,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bolt_rounded, color: _green, size: 62),
            SizedBox(height: 12),
            Text(
              '247SUREBETS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'SMARTER PICKS. EVERY MATCHDAY.',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 10,
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 30),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: _green),
            ),
          ],
        ),
      ),
    );
  }
}
