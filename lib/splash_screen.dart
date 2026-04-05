import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'auth_provider.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 4), () async {
      final authProvider = context.read<AuthProvider>();
      final isAuthenticated = await authProvider.isAuthenticated();
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          isAuthenticated ? '/home' : '/login',
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF9FDFB),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Clean Shop',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF22C55E),
              ),
            ),
            SizedBox(height: 20),
            SpinKitDoubleBounce(
              color: Color(0xFF22C55E),
              size: 50,
            ),
          ],
        ),
      ),
    );
  }
}