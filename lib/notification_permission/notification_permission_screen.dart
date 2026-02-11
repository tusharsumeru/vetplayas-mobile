import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:digitail_v1/generated/l10n.dart';
import 'package:digitail_v1/components/settings/language_selector.dart';
import '../actions/actions.dart';
import '../actions/notification.dart';

class NotificationPermissionScreen extends StatefulWidget {
  const NotificationPermissionScreen({super.key});

  @override
  State<NotificationPermissionScreen> createState() => _NotificationPermissionScreenState();
}

class _NotificationPermissionScreenState extends State<NotificationPermissionScreen> {
  bool _isLoading = false;
  bool _isRequesting = false;
  bool _fromSignup = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['fromSignup'] == true) {
        _fromSignup = true;
      }
      _checkPermissionStatus();
    });
  }

  Future<void> _checkPermissionStatus() async {
    // If backend already has notifications enabled for this device and permission is granted, skip screen.
    final alreadyEnabled = await isCurrentDeviceNotificationsEnabled();

    if (Platform.isIOS || Platform.isAndroid) {
      final status = await Permission.notification.status;
      if (status.isGranted && alreadyEnabled && mounted) {
        _goHomeWithToast(S.of(context)!.notificationAlreadyEnabled);
      }
      // Otherwise, stay on screen and let user explicitly tap Enable.
      return;
    }

    // Non-mobile platforms: just navigate home
    if (mounted) _goHomeWithToast(S.of(context)!.notificationEnabledShort);
  }

  Future<void> _requestPermissionAndRegister() async {
    setState(() {
      _isRequesting = true;
    });

    try {
      if (Platform.isIOS) {
        // Request Firebase messaging permission first (this handles iOS notification permission)
        print('Requesting Firebase messaging permission...');
        final settings = await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
        
        print('Firebase permission status: ${settings.authorizationStatus}');
        
        if (settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional) {
          // On iOS, register for remote notifications to get APNS token
          print('Registering for remote notifications...');
          await FirebaseMessaging.instance.setAutoInitEnabled(true);
          await _getFCMTokenAndNavigate(notificationsEnabled: true);
        } else {
          print('Permission denied: ${settings.authorizationStatus}');
          _showPermissionDenied();
        }
      } else if (Platform.isAndroid) {
        // Request notification permission for Android
        print('Requesting Android notification permission...');
        final status = await Permission.notification.request();
        print('Android permission status: $status');
        
        if (status.isGranted) {
          await _getFCMTokenAndNavigate(notificationsEnabled: true);
        } else {
          print('Android permission denied: $status');
          _showPermissionDenied();
        }
      } else {
        // For web or other platforms, try to get token directly
        print('Platform is not iOS or Android, getting token directly...');
        await _getFCMTokenAndNavigate(notificationsEnabled: true);
      }
    } catch (e, stackTrace) {
      print('Error in _requestPermission: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${S.of(context)!.notificationPermissionError}: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRequesting = false;
        });
      }
    }
  }

  Future<void> _getFCMTokenAndNavigate({bool? notificationsEnabled}) async {
    setState(() {
      _isLoading = true;
    });

    try {
      print('Getting FCM token...');
      
      // On iOS, single best-effort APNS fetch (no multi-retry to reduce latency)
      if (Platform.isIOS) {
        try {
          final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
          print('APNS Token: ${apnsToken != null ? apnsToken.substring(0, 20) : 'null'}');
        } catch (e) {
          print('APNS token fetch failed (continuing): $e');
        }
      }
      
      // Register token with backend (device info gathered in helper)
      print('Registering FCM token with backend...');
      final response = await registerCurrentDeviceFCMToken(
        loginDeviceId: null, // backend will assign and return loginDeviceId
        notificationsEnabled: notificationsEnabled,
      );

      print('API Response - Success: ${response.success}, Message: ${response.message}, StatusCode: ${response.statusCode}');

      if (response.success) {
        print('Token registered successfully, sending welcome-back notification...');

        // After token registration, send welcome-back notification so backend has a token
        try {
          final userResp = await getUser();
          if (userResp.success && userResp.data != null) {
            final userId = userResp.data!.user.id;
            final notifResp = _fromSignup
                ? await sendSignupWelcomeNotification(userId)
                : await sendWelcomeBackNotification(userId);
            print(
                'Welcome notification result: success=${notifResp.success}, message=${notifResp.message}, statusCode=${notifResp.statusCode}');
            // Do not show a manual local notification here; onMessage will handle it to avoid duplicates.
          } else {
            print('Could not resolve current user for welcome notification');
          }
        } catch (e, st) {
          print('Error sending welcome notification: $e');
          print(st);
        }

        print('Navigating to home...');
        // Navigate to home screen
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(S.of(context)!.notificationPermissionEnabled),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
          Navigator.pushReplacementNamed(context, "/home");
        }
      } else {
        // Even if registration fails, navigate to home (token can be registered later)
        print('Token registration failed: ${response.message}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? S.of(context)!.notificationFailedToRegisterToken),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
            ),
          );
          Navigator.pushReplacementNamed(context, "/home");
        }
      }
    } catch (e, stackTrace) {
      print('Error in _getFCMTokenAndNavigate: $e');
      print('Stack trace: $stackTrace');
      // Even if there's an error, navigate to home
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${S.of(context)!.personalDetailsError}: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
        Navigator.pushReplacementNamed(context, "/home");
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showPermissionDenied() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context)!.notificationPermissionRequired),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 4),
        ),
      );
      // Navigate to home even if permission denied
      Navigator.pushReplacementNamed(context, "/home");
    }
  }

  void _skipPermission() {
    if (_navigated) return;
    _navigated = true;
    _skipAndNavigateHome();
  }

  Future<void> _skipAndNavigateHome() async {
    try {
      // Record a skipped token (disabled) with device info
      await skipCurrentDeviceFCMToken(loginDeviceId: null);
    } catch (_) {
      // ignore errors; still navigate
    } finally {
      if (mounted) {
        Navigator.pushReplacementNamed(context, "/home");
      }
    }
  }

  void _goHomeWithToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.pushReplacementNamed(context, "/home");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.black87),
            onPressed: () => showLanguageSelector(context),
            tooltip: S.of(context)!.settingsLanguage,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_active,
                  size: 64,
                  color: Colors.blue.shade700,
                ),
              ),
              
              const SizedBox(height: 48),
              
              // Title
              Text(
                S.of(context)!.notificationsEnable,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Description
              Text(
                S.of(context)!.notificationPermissionDescription,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 48),
              
              // Benefits list
              _buildBenefitItem(Icons.check_circle, S.of(context)!.notificationsAppointments),
              const SizedBox(height: 12),
              _buildBenefitItem(Icons.check_circle, S.of(context)!.notificationsMedicalDesc),
              const SizedBox(height: 12),
              _buildBenefitItem(Icons.check_circle, S.of(context)!.notificationPermissionImportant),
              
              const SizedBox(height: 32),
              
              // Enable button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading || _isRequesting 
                      ? null 
                      : () {
                          print('=== Enable Notifications button pressed ===');
                          _requestPermissionAndRegister();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: _isLoading || _isRequesting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          S.of(context)!.notificationsEnable,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Skip button
              TextButton(
                onPressed: _isLoading || _isRequesting ? null : _skipPermission,
                child: Text(
                  S.of(context)!.notificationMaybeLater,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          color: Colors.green.shade600,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }
}

