import 'package:flutter/material.dart';
import 'package:digitail_v1/components/settings/language_selector.dart';
import 'package:digitail_v1/generated/l10n.dart';
import '../components/login/login_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: const _LoginScreenBody(),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: IconButton(
                icon: const Icon(Icons.language, color: Colors.black87),
                onPressed: () => showLanguageSelector(context),
                tooltip: S.of(context)!.settingsLanguage,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginScreenBody extends StatelessWidget {
  const _LoginScreenBody();

  @override
  Widget build(BuildContext context) {
    return const LoginComponent();
  }
}

