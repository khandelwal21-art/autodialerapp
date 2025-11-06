import 'package:autodialerapp/screens/splash_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(AutoDialerApp());
}

class AutoDialerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

