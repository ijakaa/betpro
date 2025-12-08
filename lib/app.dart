import 'package:flutter/material.dart';
import 'screens/home_screen.dart';


class BetproApp extends StatelessWidget {
const BetproApp({super.key});


@override
Widget build(BuildContext context) {
  return MaterialApp(
    title: 'TipsterPro',
    theme: ThemeData(
      primarySwatch: Colors.green,
      useMaterial3: true,
    ),
    home: const HomeScreen(),
    debugShowCheckedModeBanner: false,
    );
    
  }
  
}