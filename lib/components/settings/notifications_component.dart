import 'package:flutter/material.dart';
import 'package:digitail_v1/components/settings/language_selector.dart';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:digitail_v1/actions/actions.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class NotificationsComponent extends StatefulWidget {
  const NotificationsComponent({super.key});

  @override
  State<NotificationsComponent> createState() => _NotificationsComponentState();
}

class _NotificationsComponentState extends State<NotificationsComponent> {
  bool _notificationsEnabled = false;
  bool _isBusy = false;
  String? _status;
  bool _hasDeviceToken = false;
  bool _loadingState = true;
  bool _tokenIsActive = false;
  bool _tokenNotificationsEnabled = false;
  String? _loginDeviceId;

  @override
  void initState() {
    super.initState();
    _initState();
  }

  Future<void> _initState() async {
    setState(() {
      _loadingState = true;
    });
    try {
      final entry = await resolveCurrentDeviceTokenEntry();
      final isActive = entry?['isActive'] == true;
      final notifEnabled = entry?['notificationsEnabled'] == true;
      final loginDeviceId = entry?['loginDeviceId'] as String?;
      final hasToken = entry?['tokenId'] != null && (entry?['tokenId'] as String).isNotEmpty;
      setState(() {
        _hasDeviceToken = hasToken;
        _tokenIsActive = isActive;
        _tokenNotificationsEnabled = notifEnabled;
        _notificationsEnabled = hasToken && isActive && notifEnabled;
        _loginDeviceId = loginDeviceId;
        _loadingState = false;
      });
    } catch (_) {
      setState(() {
        _hasDeviceToken = false;
        _notificationsEnabled = false;
        _tokenIsActive = false;
        _tokenNotificationsEnabled = false;
        _loginDeviceId = null;
        _loadingState = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildNotificationAlert(),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _loadingState
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : _hasDeviceToken
                        ? (_tokenIsActive && _tokenNotificationsEnabled
                            ? _buildDisableButton()
                            : _buildEnableExistingTokenButton())
                        : _buildEnableNotificationsButton(),
              ),
                const SizedBox(height: 16),
              if (_hasDeviceToken && _notificationsEnabled)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildNotificationPreferences(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: Colors.black87,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              S.of(context)!.notificationsTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.language, size: 22, color: Colors.black87),
            onPressed: () => showLanguageSelector(context),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationAlert() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE8E8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF6B6B), width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.notifications_active,
            color: Color(0xFFFF6B6B),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.of(context)!.notificationsStayUpdated,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFF6B6B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  S.of(context)!.notificationsNotGetting,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFFF6B6B).withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnableNotificationsButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4E6BDF),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        onPressed: () {
          _onEnableTapped();
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications, color: Colors.white, size: 22),
            SizedBox(width: 8),
            Text(
              S.of(context)!.notificationsEnable,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisableButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF4E6BDF)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: _isBusy ? null : _handleDisableCurrentToken,
        child: _isBusy
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4E6BDF)),
                ),
              )
            : const Text(
                'Disable notifications for this device',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4E6BDF),
                ),
              ),
      ),
    );
  }

  Widget _buildNotificationPreferences() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_status != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _status!,
              style: TextStyle(
                color: Colors.blue.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        Text(
          S.of(context)!.notificationsPreferences,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              _NotificationPreferenceTile(
                title: S.of(context)!.notificationsAppointments,
                description: S.of(context)!.notificationsAppointmentsDesc,
                enabled: true,
                onChanged: (value) {
                  setState(() {});
                },
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              _NotificationPreferenceTile(
                title: S.of(context)!.notificationsMedical,
                description: S.of(context)!.notificationsMedicalDesc,
                enabled: true,
                onChanged: (value) {
                  setState(() {});
                },
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              _NotificationPreferenceTile(
                title: S.of(context)!.notificationsVaccination,
                description: S.of(context)!.notificationsVaccinationDesc,
                enabled: true,
                onChanged: (value) {
                  setState(() {});
                },
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              _NotificationPreferenceTile(
                title: S.of(context)!.notificationsClinic,
                description: S.of(context)!.notificationsClinicDesc,
                enabled: false,
                onChanged: (value) {
                  setState(() {});
                },
              ),
              Divider(height: 1, color: Colors.grey.shade200),
              _NotificationPreferenceTile(
                title: S.of(context)!.notificationsPromo,
                description: S.of(context)!.notificationsPromoDesc,
                enabled: false,
                onChanged: (value) {
                  setState(() {});
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _onEnableTapped() async {
    setState(() {
      _isBusy = true;
      _status = null;
    });

    try {
      // Request OS permission
      PermissionStatus status;
      if (Platform.isAndroid || Platform.isIOS) {
        status = await Permission.notification.request();
        if (!status.isGranted) {
          setState(() {
            _status = 'Notification permission denied.';
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_status!),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
      }

      // Register token with notificationsEnabled=true
      final regResp =
          await registerCurrentDeviceFCMToken(notificationsEnabled: true);
      if (regResp.success) {
        setState(() {
          _hasDeviceToken = true;
          _notificationsEnabled = true;
          _status = regResp.message ?? 'Notifications enabled for this device.';
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_status!),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        setState(() {
          _status = regResp.message ?? 'Failed to enable notifications.';
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_status!),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _status = 'Error: ${e.toString()}';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_status!),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _handleDisableCurrentToken() async {
    setState(() {
      _isBusy = true;
      _status = null;
    });

    try {
      final disableResp = await disableCurrentDeviceFCMToken();

      if (disableResp.success) {
        setState(() {
          _notificationsEnabled = false;
          _tokenNotificationsEnabled = false;
          _tokenIsActive = false;
          _hasDeviceToken = true;
          _status = disableResp.message ?? 'Notifications disabled for this device.';
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_status!),
              backgroundColor: Colors.green,
            ),
          );
        }
        return;
      }

      if (disableResp.statusCode == 404 || disableResp.statusCode == 400) {
        setState(() {
          _hasDeviceToken = false;
          _status = disableResp.message ?? 'No token found for this device.';
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_status!),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // Other errors
      setState(() {
        _status = disableResp.message ?? 'Failed to disable token.';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_status!),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _status = 'Error: ${e.toString()}';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_status!),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Widget _buildEnableExistingTokenButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF4E6BDF)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: _isBusy ? null : _handleEnableCurrentToken,
        child: _isBusy
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4E6BDF)),
                ),
              )
            : const Text(
                'Enable notifications for this device',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4E6BDF),
                ),
              ),
      ),
    );
  }

  Future<void> _handleEnableCurrentToken() async {
    setState(() {
      _isBusy = true;
      _status = null;
    });

    try {
      // Request OS permission first
      PermissionStatus status;
      if (Platform.isAndroid || Platform.isIOS) {
        status = await Permission.notification.request();
        if (!status.isGranted) {
          setState(() {
            _status = 'Notification permission denied.';
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_status!),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
      }

      // Always register the current device token (backend will reuse by device/tokenId)
      final enableResp = await registerCurrentDeviceFCMToken(
        notificationsEnabled: true,
        loginDeviceId: _loginDeviceId,
      );
      if (enableResp.success) {
        setState(() {
          _hasDeviceToken = true;
          _tokenIsActive = true;
          _tokenNotificationsEnabled = true;
          _notificationsEnabled = true;
          _status = enableResp.message ?? 'Notifications enabled for this device.';
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_status!),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        setState(() {
          _status = enableResp.message ?? 'Failed to enable token.';
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_status!),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _status = 'Error: ${e.toString()}';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_status!),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }
}

class _NotificationPreferenceTile extends StatefulWidget {
  final String title;
  final String description;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _NotificationPreferenceTile({
    required this.title,
    required this.description,
    required this.enabled,
    required this.onChanged,
  });

  @override
  State<_NotificationPreferenceTile> createState() =>
      _NotificationPreferenceTileState();
}

class _NotificationPreferenceTileState
    extends State<_NotificationPreferenceTile> {
  late bool _isEnabled;

  @override
  void initState() {
    super.initState();
    _isEnabled = widget.enabled;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.description,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: _isEnabled,
            onChanged: (value) {
              setState(() => _isEnabled = value);
              widget.onChanged(value);
            },
            activeColor: const Color(0xFF4E6BDF),
            inactiveThumbColor: Colors.grey.shade400,
          ),
        ],
      ),
    );
  }
}
