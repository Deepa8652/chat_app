import 'package:flutter/material.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/splash_auth_check.dart';


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chat App',
      theme: ThemeData(
        primaryColor: Colors.green,
        useMaterial3: true,
        ),
        home: const SplashAuthCheck(),    );
    }
  }
