import 'package:flutter/material.dart';
import 'package:digitail_v1/actions/actions.dart';
import '../components/splash_screen/splash_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    try {
      final resp = await getUser();
      if (!mounted) return;

      if (resp.success && resp.data != null) {
        Navigator.pushReplacementNamed(context, "/home");
      } else {
        await logout();
        Navigator.pushReplacementNamed(context, "/login");
      }
    } catch (_) {
      if (!mounted) return;
      await logout();
      Navigator.pushReplacementNamed(context, "/login");
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: SplashComponent(),
    );
  }
}
