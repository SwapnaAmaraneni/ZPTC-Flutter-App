import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:zptc_connect/viewmodel/splash_viewmodel.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    final splashProvider = Provider.of<SplashViewmodel>(context, listen: false);
    splashProvider.signInWithEmailAndPassword(context);
  }

  @override
  Widget build(BuildContext context) {
    final splashProvider = Provider.of<SplashViewmodel>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedOpacity(
          opacity: 1.0,
          duration: const Duration(seconds: 1),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Logo from assets
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.indigo.shade50,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Image.asset(
                    'assets/logo.png', // 👈 your logo image path
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // App Name
              const Text(
                "ZPTC Connect Mobile App",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                  letterSpacing: 1.2,
                ),
              ),

              const SizedBox(height: 8),

              // Loading indicator
              if (splashProvider.isLoading)
                const CircularProgressIndicator(
                  color: Colors.indigo,
                  strokeWidth: 2.5,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
