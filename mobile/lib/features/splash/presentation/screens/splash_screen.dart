import 'dart:async';
import 'package:flutter/material.dart';
import 'package:elearning_social_mobile/core/storage/secure_storage.dart';
import 'package:elearning_social_mobile/features/auth/presentation/screen/login_screen.dart';
import 'package:elearning_social_mobile/features/home/presentation/screen/home_screen.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateFromSplash();
  }

  Future<void> _navigateFromSplash() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final token = await SecureStorage().getToken();
    if (!mounted) return;

    final destination = token?.trim().isNotEmpty == true
        ? const HomeScreen()
        : const LoginScreen();

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => destination));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 4, 130, 213),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(flex: 2),

              //  App
              const Text(
                "E-Learning Social Platform",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0,
                ),
              ),

              const SizedBox(height: 12),

              // quote
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.0),
                child: Text(
                  "Connect, Share, and Grow.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                    letterSpacing: 0.5,
                  ),
                ),
              ),

              const Spacer(flex: 3),

              // Lottie Animation
              Lottie.asset(
                'assets/animations/student.json',
                width: 280,
                height: 220,
                fit: BoxFit.contain,
              ),

              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }
}
