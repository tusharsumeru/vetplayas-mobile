import 'package:flutter/material.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import '../reusable/paw_logo.dart';
import '../../actions/actions.dart';

class LoginComponent extends StatefulWidget {
  const LoginComponent({super.key});

  @override
  State<LoginComponent> createState() => _LoginComponentState();
}

class _LoginComponentState extends State<LoginComponent> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Rebuild whenever the locale changes
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LOGO (paw + text in line)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  PawLogo(size: 56),
                  SizedBox(width: 12),
                  Text(
                    'VetPlayas',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF3B6FF5),
                      letterSpacing: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          Center(
            child: Text(
            S.of(context)!.loginWelcome,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.blue.shade700,
                height: 1.3,
              ),
            ),
          ),

          const SizedBox(height: 32),

        Text(
          S.of(context)!.loginEmailLabel,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: Colors.black87),
            decoration: InputDecoration(
            hintText: S.of(context)!.loginEmailHint,
            hintStyle: TextStyle(color: Colors.grey.shade500),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            ),
          ),

          const SizedBox(height: 20),

        Text(
          S.of(context)!.loginPasswordLabel,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: _obscure,
          style: const TextStyle(color: Colors.black87),
            decoration: InputDecoration(
            hintText: S.of(context)!.loginPasswordHint,
            hintStyle: TextStyle(color: Colors.grey.shade500),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                disabledBackgroundColor: Colors.grey,
              ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    S.of(context)!.loginButton,
                    style: const TextStyle(
                      fontSize: 17,
                      letterSpacing: 0.4,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: TextButton(
              onPressed: _goToSignup,
            child: Text(
              S.of(context)!.loginSignupCta,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context)!.loginMissingFields),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await loginUser(email: email, password: password);

      if (response.success && response.data != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? S.of(context)!.loginLoginSuccess),
            backgroundColor: Colors.green,
          ),
        );

        if (!mounted) return;
        await _navigateAfterAuth(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? S.of(context)!.loginLoginFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${S.of(context)!.loginError}: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _goToSignup() {
    Navigator.pushNamed(context, "/signup");
  }

  Future<void> _navigateAfterAuth(BuildContext context) async {
    // Decide based on backend + OS permission; no auto-enablement
    final enabledBackend = await isCurrentDeviceNotificationsEnabled();

    if (Platform.isAndroid || Platform.isIOS) {
      final status = await Permission.notification.status;
      final hasPermission = status.isGranted;

      if (hasPermission && enabledBackend) {
        Navigator.pushReplacementNamed(context, "/home");
      } else {
        Navigator.pushReplacementNamed(context, "/notification-permission");
      }
    } else {
      Navigator.pushReplacementNamed(context, "/home");
    }
  }
}

