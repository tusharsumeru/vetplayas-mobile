import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'actions.dart';

/// Helper function to get stored access token for this library
Future<String?> _getAccessTokenForNotifications() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('accessToken');
}

/// Helper to safely decode JSON responses without throwing FormatException
Map<String, dynamic> _decodeBody(http.Response response) {
  if (response.body.isEmpty) return {};
  try {
    return jsonDecode(response.body) as Map<String, dynamic>;
  } catch (e) {
    return {
      'raw': response.body,
      'parseError': e.toString(),
    };
  }
}

/// Request model for sending a push notification to a specific user.
class SendNotificationRequest {
  final String title;
  final String body;
  final Map<String, dynamic>? data;

  SendNotificationRequest({
    required this.title,
    required this.body,
    this.data,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'body': body,
      if (data != null) 'data': data,
    };
  }
}

/// Send a push notification to all active FCM tokens of a specific user.
///
/// Calls backend route:
/// POST $baseUrl/notifications/user/:userId
///
/// Returns an [ApiResponse] where `data` contains:
///  - successCount
///  - failureCount
///  - responses (array of per-token results)
Future<ApiResponse<Map<String, dynamic>>> sendNotificationToUser({
  required String userId,
  required String title,
  required String body,
  Map<String, dynamic>? data,
}) async {
  try {
    final accessToken = await _getAccessTokenForNotifications();

    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final request = SendNotificationRequest(
      title: title,
      body: body,
      data: data,
    );

    final response = await http.post(
      Uri.parse('$baseUrl/notifications/user/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
      body: jsonEncode(request.toJson()),
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      return ApiResponse<Map<String, dynamic>>(
        success: true,
        message:
            responseData['message'] as String? ?? 'Notification sent successfully',
        data: (responseData['data'] as Map<String, dynamic>?) ?? responseData,
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      // If the backend reports unauthorized, let the caller decide how to handle it.
      // (Main auth helpers live in actions.dart)
    }

    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to send notification',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error sending notification: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Convenience: send notification when user updates their profile.
Future<ApiResponse<Map<String, dynamic>>> sendProfileUpdatedNotification(
  String userId,
) {
  return sendNotificationToUser(
    userId: userId,
    title: 'Profile Updated Successfully',
    body:
        'Your profile details have been updated. Thanks for keeping your information current.',
  );
}

/// Convenience: send notification when user logs in (welcome back).
Future<ApiResponse<Map<String, dynamic>>> sendWelcomeBackNotification(
  String userId,
) {
  return sendNotificationToUser(
    userId: userId,
    title: 'Welcome Back!',
    body:
        'Great to see you again. Manage your pets, appointments, and health records in one place.',
  );
}

/// Convenience: send notification when user signs up.
Future<ApiResponse<Map<String, dynamic>>> sendSignupWelcomeNotification(
  String userId,
) {
  return sendNotificationToUser(
    userId: userId,
    title: 'Welcome to Vetplays!',
    body:
        'Thanks for signing up. Start adding your pets, appointments, and health records.',
  );
}

/// Convenience: send notification when user changes their password.
Future<ApiResponse<Map<String, dynamic>>> sendPasswordChangedNotification(
  String userId,
) {
  return sendNotificationToUser(
    userId: userId,
    title: 'Password Changed Successfully',
    body: 'Your password has been changed.\nIf you didn\'t make this change, contact support.',
  );
}

