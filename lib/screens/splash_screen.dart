import 'package:autodialerapp/screens/autoDial_Screen.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin{

  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _scale;


  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),

    );

    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 3),(){
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) =>  AutoDialerWidget()),
      );
    });

  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // 🔵 Gradient Background (like the logo design)
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2), // move glow slightly upward (under logo)
            radius: 1.2, // controls how far the light spreads
            colors: [
              Color(0xFF082B8A), // bright royal blue (center glow)
              Color(0xFF01123B), // mid deep blue
              Color(0xFF00071A), // dark navy edges
            ],
            stops: [0.0, 0.5, 1.0],

          ),
        ),
        child: Center(
          child:  FadeTransition(
            opacity: _opacity,
            child: ScaleTransition(
              scale: _scale,
              child: Image.asset(
                "assets/images/logo1.png",
                width: 900,
              ),
            ),
          ),


        ),

      ),
    );
  }
}
