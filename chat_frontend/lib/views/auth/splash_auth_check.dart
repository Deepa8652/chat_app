import 'package:flutter/material.dart';
import '../../storage/secure_storage.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';

class SplashAuthCheck extends StatefulWidget {
  const SplashAuthCheck({super.key});

  @override
  State<SplashAuthCheck> createState() => _SplashAuthCheckState();
}

class _SplashAuthCheckState extends State<SplashAuthCheck> {
  @override
  void initState() {
    super.initState();
    checkAuth();
  }

  void checkAuth() async {
    final token = await SecureStorage.getToken();

    if (token != null && token.isNotEmpty) {
      // User is logged in
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      // Not logged in
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
