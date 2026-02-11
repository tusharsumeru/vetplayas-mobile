import 'package:flutter/material.dart';
import '../reusable/paw_logo.dart';

class SplashComponent extends StatelessWidget {
  const SplashComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: const [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PawLogo(size: 72),
              SizedBox(width: 14),
              Text(
                'VetPlayas',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF3B6FF5),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          CircularProgressIndicator(),
        ],
      ),
    );
  }
}
