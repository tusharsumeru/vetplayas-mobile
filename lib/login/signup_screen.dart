import 'package:flutter/material.dart';
import 'package:digitail_v1/components/settings/language_selector.dart';
import 'package:digitail_v1/generated/l10n.dart';
import '../components/login/password_select_component.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const SafeArea(
            child: PasswordSelectComponent(),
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
