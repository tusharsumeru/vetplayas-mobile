import 'package:flutter/material.dart';
import 'package:digitail_v1/components/settings/language_selector.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:digitail_v1/actions/actions.dart'; // Import where the changePasswordAction is located
import 'package:digitail_v1/actions/notification.dart'; // Import for password change notification

class ChangePasswordComponent extends StatefulWidget {
  const ChangePasswordComponent({super.key});

  @override
  State<ChangePasswordComponent> createState() =>
      _ChangePasswordComponentState();
}

class _ChangePasswordComponentState extends State<ChangePasswordComponent> {
  late TextEditingController _currentPasswordController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;

  bool _currentPasswordVisible = false;
  bool _newPasswordVisible = false;
  bool _confirmPasswordVisible = false;

  bool _hasUpperCase = false;
  bool _hasLowerCase = false;
  bool _hasNumbers = false;
  bool _hasSpecialChar = false;
  bool _hasMinLength = false;

  String? _passwordMatchError;

  @override
  void initState() {
    super.initState();
    _currentPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    _newPasswordController.addListener(_updatePasswordStrength);
    _confirmPasswordController.addListener(_updatePasswordMatch);
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _updatePasswordStrength() {
    final password = _newPasswordController.text;
    setState(() {
      _hasUpperCase = password.contains(RegExp(r'[A-Z]'));
      _hasLowerCase = password.contains(RegExp(r'[a-z]'));
      _hasNumbers = password.contains(RegExp(r'[0-9]'));
      _hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
      _hasMinLength = password.length >= 8;
    });
  }

  void _updatePasswordMatch() {
    setState(() {
      if (_confirmPasswordController.text.isEmpty) {
        _passwordMatchError = null;
      } else if (_newPasswordController.text !=
          _confirmPasswordController.text) {
        _passwordMatchError = S.of(context)!.changePasswordMatch;
      } else {
        _passwordMatchError = null;
      }
    });
  }

  bool get _isPasswordStrong =>
      _hasUpperCase &&
      _hasLowerCase &&
      _hasNumbers &&
      _hasSpecialChar &&
      _hasMinLength;

  bool get _canSubmit =>
      _currentPasswordController.text.isNotEmpty &&
      _newPasswordController.text.isNotEmpty &&
      _confirmPasswordController.text.isNotEmpty &&
      _isPasswordStrong &&
      _passwordMatchError == null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildPasswordIcon(),
                      const SizedBox(height: 20),
                      _buildCurrentPasswordField(),
                      const SizedBox(height: 16),
                      _buildNewPasswordField(),
                      const SizedBox(height: 12),
                      _buildPasswordStrengthIndicator(),
                      const SizedBox(height: 16),
                      _buildConfirmPasswordField(),
                      if (_passwordMatchError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _passwordMatchError!,
                            style: const TextStyle(
                              color: Color(0xFFFF6B6B),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      _buildChangePasswordButton(),
                      const SizedBox(height: 8),
                      _buildForgotPasswordLink(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: Colors.black87,
            ),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              S.of(context)!.changePasswordTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.language, size: 20, color: Colors.black87),
            onPressed: () => showLanguageSelector(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordIcon() {
    return Center(
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.lock_outlined,
          size: 40,
          color: Color(0xFF4E6BDF),
        ),
      ),
    );
  }

  Widget _buildCurrentPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context)!.changePasswordCurrent,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _currentPasswordController,
          obscureText: !_currentPasswordVisible,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: S.of(context)!.changePasswordHintCurrent,
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF4E6BDF), width: 1.5),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _currentPasswordVisible
                    ? Icons.visibility
                    : Icons.visibility_off,
                color: Colors.grey.shade600,
                size: 18,
              ),
              onPressed: () => setState(
                () => _currentPasswordVisible = !_currentPasswordVisible,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNewPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context)!.changePasswordNew,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _newPasswordController,
          obscureText: !_newPasswordVisible,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: S.of(context)!.changePasswordHintNew,
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF4E6BDF), width: 1.5),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _newPasswordVisible ? Icons.visibility : Icons.visibility_off,
                color: Colors.grey.shade600,
                size: 18,
              ),
              onPressed: () =>
                  setState(() => _newPasswordVisible = !_newPasswordVisible),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordStrengthIndicator() {
    final strength = _calculatePasswordStrength();
    final strengthColor = _getStrengthColor(strength);
    final strengthText = _getStrengthText(strength);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              S.of(context)!.changePasswordStrength,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            Text(
              strengthText,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: strengthColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: strength / 100,
            minHeight: 4,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildCompactRequirementRow(
                S.of(context)!.changePasswordRequirement8Chars,
                _hasMinLength,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCompactRequirementRow(
                S.of(context)!.changePasswordRequirementUppercase,
                _hasUpperCase,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _buildCompactRequirementRow(
                S.of(context)!.changePasswordRequirementLowercase,
                _hasLowerCase,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCompactRequirementRow(
                S.of(context)!.changePasswordRequirementNumber,
                _hasNumbers,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _buildCompactRequirementRow(
                S.of(context)!.changePasswordRequirementSpecial,
                _hasSpecialChar,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: SizedBox.shrink()),
          ],
        ),
      ],
    );
  }

  Widget _buildCompactRequirementRow(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.circle_outlined,
            size: 14,
            color: isMet ? const Color(0xFF4CAF50) : Colors.grey.shade400,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isMet ? Colors.grey.shade800 : Colors.grey.shade500,
                decoration: isMet ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context)!.changePasswordConfirm,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _confirmPasswordController,
          obscureText: !_confirmPasswordVisible,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: S.of(context)!.changePasswordHintConfirm,
            hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: _passwordMatchError != null
                    ? const Color(0xFFFF6B6B)
                    : Colors.grey.shade300,
                width: 1,
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: _passwordMatchError != null
                    ? const Color(0xFFFF6B6B)
                    : const Color(0xFF4E6BDF),
                width: 1.5,
              ),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _confirmPasswordVisible
                    ? Icons.visibility
                    : Icons.visibility_off,
                color: Colors.grey.shade600,
                size: 18,
              ),
              onPressed: () => setState(
                () => _confirmPasswordVisible = !_confirmPasswordVisible,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChangePasswordButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _canSubmit
              ? const Color(0xFF4E6BDF)
              : Colors.grey.shade300,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
        onPressed: _canSubmit ? _changePassword : null,
        child: Text(
          S.of(context)!.changePasswordButton,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _canSubmit ? Colors.white : Colors.grey.shade600,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  Future<void> _changePassword() async {
    FocusScope.of(context).unfocus();

    final currentPassword = _currentPasswordController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    setState(() {});

    if (newPassword != confirmPassword) {
      setState(() {
        _passwordMatchError = S.of(context)!.changePasswordMatch;
      });
      return;
    }

    try {
      // Fetch the current user to get their ID
      final userResponse = await getUser();
      if (!mounted) return;
      
      if (!userResponse.success || userResponse.data == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userResponse.message ?? S.of(context)!.changePasswordFailedToFetchUser),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final userId = userResponse.data!.user.id;
      if (userId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(S.of(context)!.changePasswordUserIdNotFound),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      print('Password change: Calling changePassword API for user: $userId');
      final response = await changePassword(
        id: userId,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (!mounted) return;
      print('Password change: API response - success=${response.success}, message=${response.message}');
      if (response.success) {
        // Send push notification for password change (same way as login/signup)
        try {
          print('Password change: Sending notification for user: $userId');
          final notifResponse = await sendPasswordChangedNotification(userId);
          print('Password change notification result: success=${notifResponse.success}, message=${notifResponse.message}, statusCode=${notifResponse.statusCode}');
          
          if (notifResponse.success) {
            print('Password change notification sent successfully');
            if (notifResponse.data != null) {
              print('Notification data: ${notifResponse.data}');
            }
          } else {
            print('Failed to send password change notification: ${notifResponse.message}');
          }
        } catch (e, stackTrace) {
          // Don't block success if notification fails, but log the error
          print('Password change: Error sending notification: $e');
          print('Password change: Stack trace: $stackTrace');
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? S.of(context)!.changePasswordSuccess),
            backgroundColor: Colors.green,
          ),
        );
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        setState(() {
          _passwordMatchError = null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? S.of(context)!.changePasswordFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${S.of(context)!.personalDetailsError}: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildForgotPasswordLink() {
    return Center(
      child: Column(
        children: [
          Text(
            'Forgot password?',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _openPasswordRecovery,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 24),
            ),
            child: const Text(
              'RECOVER PASSWORD',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4E6BDF),
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _calculatePasswordStrength() {
    int strength = 0;
    if (_hasMinLength) strength += 20;
    if (_hasUpperCase) strength += 20;
    if (_hasLowerCase) strength += 20;
    if (_hasNumbers) strength += 20;
    if (_hasSpecialChar) strength += 20;
    return strength;
  }

  Color _getStrengthColor(int strength) {
    if (strength < 40) return const Color(0xFFFF6B6B);
    if (strength < 80) return const Color(0xFFFFA500);
    return const Color(0xFF4CAF50);
  }

  String _getStrengthText(int strength) {
    if (strength < 40) return S.of(context)!.changePasswordWeak;
    if (strength < 80) return S.of(context)!.changePasswordFair;
    return S.of(context)!.changePasswordStrong;
  }


  void _openPasswordRecovery() {
    // TODO: Implement password recovery
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.of(context)!.changePasswordOpeningRecovery)),
    );
  }
}
