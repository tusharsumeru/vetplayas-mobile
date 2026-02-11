import 'package:flutter/material.dart';
import 'package:digitail_v1/actions/actions.dart';
import 'package:digitail_v1/actions/notification.dart';
import 'package:digitail_v1/generated/l10n.dart';

class PersonalDetailsComponent extends StatefulWidget {
  const PersonalDetailsComponent({super.key});

  @override
  State<PersonalDetailsComponent> createState() =>
      _PersonalDetailsComponentState();
}

class _PersonalDetailsComponentState extends State<PersonalDetailsComponent> {
  late Future<ApiResponse<GetUserResponse>> _future;
  final _passwordController = TextEditingController();
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _future = getUser();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.of(context)!.settingsPersonalDetails,
          style: const TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          TextButton(
            onPressed: _toggleEdit,
            child: Text(
              _isEditing ? S.of(context)!.commonCancel : S.of(context)!.commonEdit,
              style: const TextStyle(color: Color(0xFF3B6FF5)),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: FutureBuilder<ApiResponse<GetUserResponse>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return _buildError(S.of(context)!.personalDetailsSomethingWentWrong);
            }

            final response = snapshot.data;
            if (response == null || !response.success || response.data == null) {
              return _buildError(
                  response?.message ?? S.of(context)!.personalDetailsUnableToLoadProfile);
            }

            final user = response.data!.user;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(user.name, user.email),
                  const SizedBox(height: 20),
                  _buildInfoCard(user),
                  const SizedBox(height: 20),
                  _buildActions(user),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(String name, String email) {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: const Color(0xFFEDF1FF),
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: const TextStyle(
              fontSize: 22,
              color: Color(0xFF3B6FF5),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isNotEmpty ? name : S.of(context)!.personalDetailsUser,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(User user) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _infoRow(
              S.of(context)!.signupNameLabel,
              user.name,
              textColor: Colors.black,
            ),
            const Divider(height: 24),
            _infoRow(
              S.of(context)!.signupEmailLabel,
              user.email,
              textColor: Colors.black,
            ),
            const Divider(height: 24),
            if (_isEditing) ...[
              _editField(
                label: S.of(context)!.personalDetailsNewPassword,
                controller: _passwordController,
                hint: S.of(context)!.personalDetailsLeaveBlank,
                obscure: true,
                textColor: Colors.black,
              ),
              const Divider(height: 24),
            ],
            _infoRow(S.of(context)!.settingsLanguage, user.language ?? S.of(context)!.personalDetailsNotSet),
            const Divider(height: 24),
            _infoRow(S.of(context)!.personalDetailsCurrency, user.currency ?? S.of(context)!.personalDetailsNotSet),
            if (user.role != null) ...[
              const Divider(height: 24),
              _infoRow(S.of(context)!.personalDetailsRole, user.role?['name'] ?? '${user.role}'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _editField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    Color? textColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure,
          style: TextStyle(color: textColor ?? Colors.black87),
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    Color? backgroundColor,
    Color? textColor,
  }) {
    final labelColor = textColor ?? Colors.grey.shade700;
    final valueColor = textColor ?? Colors.black;

    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            color: labelColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value.isNotEmpty ? value : '—',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 15,
              color: valueColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    if (backgroundColor != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: row,
      );
    }

    return row;
  }

  Widget _buildActions(User user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isEditing)
          ElevatedButton(
            onPressed: _isSaving ? null : () => _saveChanges(user.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B6FF5),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: _isSaving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    S.of(context)!.personalDetailsSaveChanges,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _isDeleting ? null : () => _confirmDelete(user.id),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            side: const BorderSide(color: Colors.red),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: _isDeleting
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                  ),
                )
              : Text(
                  S.of(context)!.personalDetailsDeleteAccount,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ],
    );
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (!_isEditing) {
        _passwordController.clear();
      }
    });
  }

  Future<void> _saveChanges(String userId) async {
    final password = _passwordController.text.trim();

    setState(() {
      _isSaving = true;
    });

    try {
      final resp = await updateUser(
        id: userId,
        // Name/Email are not editable here
        password: password.isNotEmpty ? password : null,
      );

      if (!mounted) return;

      if (resp.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.message ?? S.of(context)!.personalDetailsProfileUpdated),
            backgroundColor: Colors.green,
          ),
        );

        // Send profile-updated notification
        try {
          await sendProfileUpdatedNotification(userId);
        } catch (_) {
          // Ignore notification errors
        }

        _passwordController.clear();
        setState(() {
          _isEditing = false;
          _future = getUser();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.message ?? S.of(context)!.personalDetailsFailedToUpdate),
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
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _confirmDelete(String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            S.of(context)!.personalDetailsDeleteAccount,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          content: Text(
            S.of(context)!.personalDetailsDeleteConfirm,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black,
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                S.of(context)!.commonCancel,
                style: const TextStyle(color: Colors.black),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                S.of(context)!.commonDelete,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      final resp = await deleteUser(userId);
      if (!mounted) return;

      if (resp.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.message ?? S.of(context)!.personalDetailsAccountDeleted),
            backgroundColor: Colors.green,
          ),
        );
        await logout();
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.message ?? S.of(context)!.personalDetailsFailedToDeleteAccount),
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
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 36),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _future = getUser();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B6FF5),
              ),
              child: Text(S.of(context)!.commonRetry),
            ),
          ],
        ),
      ),
    );
  }
}

