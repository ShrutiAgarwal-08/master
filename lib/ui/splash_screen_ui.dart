import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_bloc_app/ui/todo_page_ui.dart';
import 'login_page_ui.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<StatefulWidget> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    //verify token
    _verifyToken();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE1BEE7),
      body: Center(
        child: Image.asset(
          'assets/app_logo/todo_app_logo.png',
          height: 150,
          width: 150,
        ),
      ),
    );
  }

  void _verifyToken() async {
    final prefs = await SharedPreferences.getInstance();
    final existingToken = prefs.getString('token');
    final userID = prefs.getInt('userID');
    final username = prefs.getString('username');
    log('Existing token: $existingToken');
    log('UserId: $userID');
    log('Username: $username');
    if (existingToken == null || existingToken.isEmpty || JwtDecoder.isExpired(existingToken)) {
      // Redirect after 3 seconds
      Timer(const Duration(seconds: 2), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      });
    }else {
      // Token is valid → Go to dashboard page
      Timer(const Duration(seconds: 2), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ToDoPage(username: username!, token: existingToken, userId: userID!)),
        );
      });
    }
  }
}
