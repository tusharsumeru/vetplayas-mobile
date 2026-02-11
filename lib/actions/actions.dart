import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:device_info_plus/device_info_plus.dart';

// Base API URL - Update this with your actual backend URL
const String baseUrl = 'https://orthoptic-karan-leftward.ngrok-free.dev/api/v1'; // Change to your backend URL

const String mediaBaseUrl = 'https://orthoptic-karan-leftward.ngrok-free.dev';


// API Response Models
class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final int? statusCode;

  ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.statusCode,
  });
}

// Clinic model
class Clinic {
  final String id;
  final String? clinicId;
  final String name;
  final String? address;
  final List<String> services; // ✅ ADD THIS

  Clinic({
    required this.id,
    required this.name,
    this.clinicId,
    this.address,
    this.services = const [],
  });

  factory Clinic.fromJson(Map<String, dynamic> json) {
    return Clinic(
      id: json['_id'] ?? json['id'] ?? '',
      clinicId: json['clinic_id'] as String?,
      name: json['clinic_name'] ?? json['name'] ?? '',
      address: (json['clinc_location'] is Map<String, dynamic>)
          ? json['clinc_location']['address']
          : json['address'],
      services: json['clinic_services'] != null
          ? List<String>.from(json['clinic_services'])
          : [],
    );
  }
}

class RegisterRequest {
  final String name;
  final String email;
  final String password;
  final String? role;

  RegisterRequest({
    required this.name,
    required this.email,
    required this.password,
    this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      if (role != null) 'role': role,
    };
  }
}

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

class UserData {
  final String email;
  final String name;
  final String? language;
  final String? currency;
  final String? accessToken;

  UserData({
    required this.email,
    required this.name,
    this.language,
    this.currency,
    this.accessToken,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      email: json['email'] ?? '',
      name: json['name'] ?? '',
      language: json['language'],
      currency: json['currency'],
      accessToken: json['accessToken'],
    );
  }
}

class LoginResponse {
  final String message;
  final UserData data;

  LoginResponse({
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      message: json['message'] ?? '',
      data: UserData.fromJson(json['data'] ?? {}),
    );
  }
}

class RegisterResponse {
  final String message;
  final Map<String, dynamic>? newUser;

  RegisterResponse({
    required this.message,
    this.newUser,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      message: json['message'] ?? '',
      newUser: json['newUser'],
    );
  }
}

class User {
  final String id;
  final String name;
  final String email;
  final String? language;
  final String? currency;
  final Map<String, dynamic>? role;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.language,
    this.currency,
    this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      language: json['language'],
      currency: json['currency'],
      role: json['role'],
    );
  }
}

class GetUserResponse {
  final String message;
  final User user;

  GetUserResponse({
    required this.message,
    required this.user,
  });

  factory GetUserResponse.fromJson(Map<String, dynamic> json) {
    return GetUserResponse(
      message: json['message'] ?? '',
      user: User.fromJson(json['data']?['user'] ?? {}),
    );
  }
}

// Species model
class Species {
  final String id;
  final String name;
  final String? speciesId;
  final String? image;
  final String? description;

  Species({
    required this.id,
    required this.name,
    this.speciesId,
    this.image,
    this.description,
  });

  factory Species.fromJson(Map<String, dynamic> json) {
    return Species(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      speciesId: json['speciesId'] as String?,
      image: '$mediaBaseUrl${json['image'] as String?}',
      description: json['description'] as String?,
    );
  }
}

// Breed model
class Breed {
  final String id;
  final String name;
  final String? speciesId;

  Breed({
    required this.id,
    required this.name,
    this.speciesId,
  });

  factory Breed.fromJson(Map<String, dynamic> json) {
    // Backend can send species in multiple shapes:
    // - { species: "speciesObjectId" }
    // - { speciesId: "speciesObjectId" }
    // - { species: { _id: "speciesObjectId", ... } }
    final dynamic rawSpecies = json['species'];
    String? resolvedSpeciesId;

    if (json['speciesId'] is String) {
      resolvedSpeciesId = json['speciesId'] as String;
    } else if (rawSpecies is String) {
      // When species is directly an id string
      resolvedSpeciesId = rawSpecies;
    } else if (rawSpecies is Map<String, dynamic>) {
      // When species is a populated object
      resolvedSpeciesId =
          (rawSpecies['_id'] ?? rawSpecies['id'] ?? rawSpecies['speciesId'])
              ?.toString();
    }

    return Breed(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      speciesId: resolvedSpeciesId,
    );
  }
}

class Patient {
  final String id;
  final String name;
  final Species species;
  final List<Breed> breeds;
  final String? gender;
  final String? birthDate;
  final String? reproductiveStatus;
  final dynamic weight;
  final List<String> allergies;
  final String? photoUrl;
  final String? color;
  final String? bloodType;
  final String? distinctiveMarks;
  final String? microchipCode;
  final String? passportId;
  final String? insuranceNumber;
  final DateTime? createdAt;

  Patient({
    required this.id,
    required this.name,
    required this.species,
    required this.breeds,
    this.gender,
    this.birthDate,
    this.reproductiveStatus,
    this.weight,
    this.allergies = const [],
    this.photoUrl,
    this.color,
    this.bloodType,
    this.distinctiveMarks,
    this.microchipCode,
    this.passportId,
    this.insuranceNumber,
    this.createdAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    // Handle species - can be a populated object or just an ID string
    Map<String, dynamic> speciesJson;
    final rawSpecies = json['species'];
    if (rawSpecies is String) {
      // If species is just an ID string, create a minimal species object
      speciesJson = {
        'id': rawSpecies,
        '_id': rawSpecies,
        'name': '',
      };
    } else if (rawSpecies is Map<String, dynamic>) {
      speciesJson = rawSpecies;
    } else {
      speciesJson = {};
    }

    // Handle breeds - can be a list of populated objects or just ID strings
    List<dynamic> breedsJson = json['breeds'] as List<dynamic>? ?? [];
    final processedBreeds = breedsJson.map((b) {
      if (b is String) {
        // If breed is just an ID string, create a minimal breed object
        return {
          'id': b,
          '_id': b,
          'name': '',
        };
      } else if (b is Map<String, dynamic>) {
        return b;
      }
      return <String, dynamic>{};
    }).toList();

    return Patient(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      species: Species.fromJson(speciesJson),
      breeds: processedBreeds
          .map((e) => Breed.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      gender: json['gender'],
      birthDate: json['birthDate'],
      reproductiveStatus: json['reproductiveStatus'],
      weight: json['weight'],
      allergies: () {
        final rawAllergies = json['allergies'];
        if (rawAllergies == null) return <String>[];
        
        // If it's a List, process each element
        if (rawAllergies is List) {
          final List<String> result = [];
          for (final item in rawAllergies) {
            if (item is String) {
              // If the string looks like a JSON array, try to parse it
              final trimmed = item.trim();
              if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
                try {
                  final parsed = jsonDecode(trimmed);
                  if (parsed is List) {
                    // Add all items from the parsed array
                    for (final parsedItem in parsed) {
                      final str = parsedItem.toString().trim();
                      if (str.isNotEmpty && !result.contains(str)) {
                        result.add(str);
                      }
                    }
                  } else {
                    // If parsed is not a list, add it as a single item
                    final str = parsed.toString().trim();
                    if (str.isNotEmpty && !result.contains(str)) {
                      result.add(str);
                    }
                  }
                } catch (e) {
                  // If JSON parsing fails, treat the whole string as one allergy
                  if (trimmed.isNotEmpty && !result.contains(trimmed)) {
                    result.add(trimmed);
                  }
                }
              } else {
                // Regular string, add it directly
                if (trimmed.isNotEmpty && !result.contains(trimmed)) {
                  result.add(trimmed);
                }
              }
            } else {
              // Non-string item, convert to string
              final str = item.toString().trim();
              if (str.isNotEmpty && !result.contains(str)) {
                result.add(str);
              }
            }
          }
          return result;
        }
        
        // If it's a String, try to parse it as JSON
        if (rawAllergies is String) {
          final trimmed = rawAllergies.trim();
          if (trimmed.startsWith('[') && trimmed.endsWith(']')) {
            try {
              final parsed = jsonDecode(trimmed);
              if (parsed is List) {
                return parsed.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList().cast<String>();
              }
            } catch (e) {
              // If JSON parsing fails, treat it as a single allergy string
              if (trimmed.isNotEmpty) {
                return [trimmed];
              }
            }
          } else {
            // Regular string, return as single item
            if (trimmed.isNotEmpty) {
              return [trimmed];
            }
          }
        }
        
        return <String>[];
      }(),
      photoUrl: json['photoUrl'] != null && json['photoUrl'].toString().isNotEmpty
          ? '$mediaBaseUrl${json['photoUrl']}'
          : null,
      color: json['color'] as String?,
      bloodType: json['bloodType'] as String?,
      distinctiveMarks: json['distinctiveMarks'] as String?,
      microchipCode: json['microchipCode'] as String?,
      passportId: json['passportId'] as String?,
      insuranceNumber: json['insuranceNumber'] as String?,
      createdAt: json['createdAt'] != null
          ? (() {
              try {
                return DateTime.parse(json['createdAt'].toString());
              } catch (e) {
                return null;
              }
            })()
          : json['created'] != null
              ? (() {
                  try {
                    return DateTime.parse(json['created'].toString());
                  } catch (e) {
                    return null;
                  }
                })()
              : null,
    );
  }
}

// Helper function to sort pets by creation date (newest first)
List<Patient> sortPetsByCreatedDate(List<Patient> pets) {
  return List<Patient>.from(pets)..sort((a, b) {
    // If both have createdAt, sort by date (newest first)
    if (a.createdAt != null && b.createdAt != null) {
      return b.createdAt!.compareTo(a.createdAt!);
    }
    // If only one has createdAt, prioritize it
    if (a.createdAt != null) return -1;
    if (b.createdAt != null) return 1;
    // Fallback: sort by id (newest id first, assuming sequential IDs)
    return b.id.compareTo(a.id);
  });
}

// Helper function to get stored access token
Future<String?> _getAccessToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('accessToken');
}

// Helper function to save access token
Future<void> _saveAccessToken(String token) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('accessToken', token);
}

// Helper function to save loginDeviceId for this session/device
Future<void> _saveLoginDeviceId(String loginDeviceId) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('loginDeviceId', loginDeviceId);
}

// Helper function to get stored loginDeviceId
Future<String?> _getLoginDeviceId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('loginDeviceId');
}

// Helper function to clear stored loginDeviceId
Future<void> _clearLoginDeviceId() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('loginDeviceId');
}

class _DeviceIdentity {
  final String? deviceId;
  final String? deviceName;
  final String platform;
  _DeviceIdentity({this.deviceId, this.deviceName, required this.platform});
}

Future<_DeviceIdentity> _getDeviceIdentity() async {
  final info = DeviceInfoPlugin();
  if (Platform.isAndroid) {
    final android = await info.androidInfo;
    return _DeviceIdentity(
      deviceId: android.id,
      deviceName: android.model,
      platform: 'Android',
    );
  } else if (Platform.isIOS) {
    final ios = await info.iosInfo;
    return _DeviceIdentity(
      deviceId: ios.identifierForVendor,
      deviceName: ios.name,
      platform: 'iOS',
    );
  }
  return _DeviceIdentity(deviceId: null, deviceName: null, platform: 'Web');
}

/// Resolve current device token entry (tokenId + loginDeviceId) from server list.
Future<Map<String, dynamic>?> _resolveCurrentDeviceTokenEntry() async {
  final currentToken = await FirebaseMessaging.instance.getToken();
  final device = await _getDeviceIdentity();
  final tokensResp = await getFCMTokens();
  if (!tokensResp.success || tokensResp.data == null) return null;

  // First try exact token match
  for (final t in tokensResp.data!) {
    if (t is Map<String, dynamic>) {
      if (currentToken != null && t['token'] == currentToken) {
        return {
          'tokenId': t['_id'] as String?,
          'loginDeviceId': t['loginDeviceId'] as String?,
          'isActive': t['isActive'] as bool?,
          'notificationsEnabled': t['notificationsEnabled'] as bool?,
        };
      }
    }
  }

  // Fallback: match by deviceId/deviceName
  for (final t in tokensResp.data!) {
    if (t is Map<String, dynamic>) {
      final matchesDeviceId =
          device.deviceId != null && t['deviceId'] == device.deviceId;
      final matchesDeviceName =
          device.deviceName != null && t['deviceName'] == device.deviceName;
      if (matchesDeviceId || matchesDeviceName) {
        return {
          'tokenId': t['_id'] as String?,
          'loginDeviceId': t['loginDeviceId'] as String?,
          'isActive': t['isActive'] as bool?,
          'notificationsEnabled': t['notificationsEnabled'] as bool?,
        };
      }
    }
  }

  return null;
}

/// Public helper to resolve current device tokenId (if any) from server.
Future<String?> resolveCurrentDeviceTokenId() async {
  final entry = await _resolveCurrentDeviceTokenEntry();
  final tokenId = entry?['tokenId'];
  if (tokenId != null && tokenId.isNotEmpty) {
    return tokenId;
  }
  return null;
}

/// Public helper to resolve full token entry for current device.
Future<Map<String, dynamic>?> resolveCurrentDeviceTokenEntry() async {
  return _resolveCurrentDeviceTokenEntry();
}

/// Register FCM token for the current device (fetches token + device info automatically).
Future<ApiResponse<Map<String, dynamic>>> registerCurrentDeviceFCMToken({
  String? loginDeviceId,
  bool? notificationsEnabled, // only set to true when user explicitly enables
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (fcmToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'Failed to get FCM token',
        statusCode: 500,
      );
    }

    final device = await _getDeviceIdentity();

    final response = await registerFCMToken(
      token: fcmToken,
      deviceId: device.deviceId,
      deviceName: device.deviceName,
      platform: device.platform,
      loginDeviceId: loginDeviceId,
      notificationsEnabled: notificationsEnabled,
    );

    // Persist loginDeviceId if backend returns it
    String? resolvedLoginDeviceId = (response.data?['loginDeviceId'] as String?);

    // If not directly returned, try to extract from returned fcmTokens by token match
    if (resolvedLoginDeviceId == null || resolvedLoginDeviceId.isEmpty) {
      final tokens = response.data?['fcmTokens'];
      if (tokens is List) {
        for (final t in tokens) {
          if (t is Map<String, dynamic>) {
            if (t['token'] == fcmToken && t['loginDeviceId'] is String) {
              resolvedLoginDeviceId = t['loginDeviceId'] as String;
              break;
            }
          }
        }
      }
    }

    if (resolvedLoginDeviceId != null && resolvedLoginDeviceId.isNotEmpty) {
      await _saveLoginDeviceId(resolvedLoginDeviceId);
    }

    return response;
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error registering FCM token: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Fetch all FCM tokens for the current user (server-side view).
Future<ApiResponse<List<dynamic>>> getFCMTokens() async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<List<dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/fcm-tokens'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      final List<dynamic> list = responseData['data']?['fcmTokens'] as List<dynamic>? ?? [];
      return ApiResponse<List<dynamic>>(
        success: true,
        message: responseData['message'] as String?,
        data: list,
        statusCode: response.statusCode,
      );
    }

    return ApiResponse<List<dynamic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to fetch FCM tokens',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<List<dynamic>>(
      success: false,
      message: 'Error fetching FCM tokens: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Resolve loginDeviceId by matching the current FCM token to the server list.
Future<String?> _resolveLoginDeviceIdFromServer() async {
  try {
    final currentToken = await FirebaseMessaging.instance.getToken();
    if (currentToken == null) return null;

    final tokensResp = await getFCMTokens();
    if (!tokensResp.success || tokensResp.data == null) return null;

    for (final t in tokensResp.data!) {
      if (t is Map<String, dynamic>) {
        if (t['token'] == currentToken) {
          final loginDeviceId = t['loginDeviceId'] as String?;
          if (loginDeviceId != null && loginDeviceId.isNotEmpty) {
            await _saveLoginDeviceId(loginDeviceId);
            return loginDeviceId;
          }
        }
      }
    }
  } catch (_) {
    return null;
  }
  return null;
}

/// Check if current device already has notifications enabled (isActive + notificationsEnabled).
/// Also persists loginDeviceId if found.
Future<bool> isCurrentDeviceNotificationsEnabled() async {
  try {
    final currentToken = await FirebaseMessaging.instance.getToken();
    if (currentToken == null) return false;

    final tokensResp = await getFCMTokens();
    if (!tokensResp.success || tokensResp.data == null) return false;

    // First try exact token match
    for (final t in tokensResp.data!) {
      if (t is Map<String, dynamic>) {
        if (t['token'] == currentToken) {
          final loginDeviceId = t['loginDeviceId'] as String?;
          if (loginDeviceId != null && loginDeviceId.isNotEmpty) {
            await _saveLoginDeviceId(loginDeviceId);
          }
          final isActive = t['isActive'] == true;
          final enabled = t['notificationsEnabled'] == true;
          return isActive && enabled;
        }
      }
    }

    // Fallback: match by deviceId/deviceName if token changed
    final device = await _getDeviceIdentity();
    for (final t in tokensResp.data!) {
      if (t is Map<String, dynamic>) {
        final matchesDeviceId =
            device.deviceId != null && t['deviceId'] == device.deviceId;
        final matchesDeviceName =
            device.deviceName != null && t['deviceName'] == device.deviceName;
        if (matchesDeviceId || matchesDeviceName) {
          final loginDeviceId = t['loginDeviceId'] as String?;
          if (loginDeviceId != null && loginDeviceId.isNotEmpty) {
            await _saveLoginDeviceId(loginDeviceId);
          }
          final isActive = t['isActive'] == true;
          final enabled = t['notificationsEnabled'] == true;
          return isActive && enabled;
        }
      }
    }
  } catch (_) {
    return false;
  }
  return false;
}

/// Disable a specific FCM token by tokenId.
Future<ApiResponse<Map<String, dynamic>>> disableFCMToken(String tokenId) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/users/fcm-token/$tokenId/disable'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      return ApiResponse<Map<String, dynamic>>(
        success: true,
        message: responseData['message'] as String?,
        data: responseData['data'] as Map<String, dynamic>?,
        statusCode: response.statusCode,
      );
    }

    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to disable FCM token',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error disabling FCM token: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Disable the current device token if it exists.
Future<ApiResponse<Map<String, dynamic>>> disableCurrentDeviceFCMToken() async {
  final entry = await _resolveCurrentDeviceTokenEntry();
  final tokenId = entry?['tokenId'];
  if (tokenId == null || tokenId.isEmpty) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'No FCM token found for this device.',
      statusCode: 404,
    );
  }
  return disableFCMToken(tokenId);
}

/// Enable a specific FCM token by tokenId.
Future<ApiResponse<Map<String, dynamic>>> enableFCMToken(String tokenId) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/users/fcm-token/$tokenId/enable'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      return ApiResponse<Map<String, dynamic>>(
        success: true,
        message: responseData['message'] as String?,
        data: responseData['data'] as Map<String, dynamic>?,
        statusCode: response.statusCode,
      );
    }

    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to enable FCM token',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error enabling FCM token: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Enable the current device token if it exists.
Future<ApiResponse<Map<String, dynamic>>> enableCurrentDeviceFCMToken() async {
  final entry = await _resolveCurrentDeviceTokenEntry();
  final tokenId = entry?['tokenId'];
  if (tokenId == null || tokenId.isEmpty) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'No FCM token found for this device.',
      statusCode: 404,
    );
  }
  return enableFCMToken(tokenId);
}

// Helper function to clear stored tokens
Future<void> _clearTokens() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('accessToken');
  await prefs.remove('refreshToken');
}

// Helper to safely decode JSON responses without throwing FormatException
Map<String, dynamic> _decodeBody(http.Response response) {
  if (response.body.isEmpty) return {};
  try {
    return jsonDecode(response.body) as Map<String, dynamic>;
  } catch (e) {
    // Return raw body so caller can surface backend error/html if any
    return {
      'raw': response.body,
      'parseError': e.toString(),
    };
  }
}

/// Register a new user
/// 
/// Returns ApiResponse with RegisterResponse data on success
Future<ApiResponse<RegisterResponse>> registerUser({
  required String name,
  required String email,
  required String password,
  String? role, // must be an ObjectId if provided
}) async {
  try {
    final request = RegisterRequest(
      name: name,
      email: email,
      password: password,
      role: role,
    );

    final response = await http.post(
      Uri.parse('$baseUrl/users/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(request.toJson()),
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 201) {
      return ApiResponse<RegisterResponse>(
        success: true,
        message: responseData['message'] as String?,
        data: RegisterResponse.fromJson(responseData),
        statusCode: response.statusCode,
      );
    } else {
      return ApiResponse<RegisterResponse>(
        success: false,
        message: responseData['message'] as String? ??
            parseError ??
            'Registration failed',
        statusCode: response.statusCode,
      );
    }
  } catch (e) {
    return ApiResponse<RegisterResponse>(
      success: false,
      message: 'Error registering user: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Login user
/// 
/// Returns ApiResponse with LoginResponse data on success
/// Cookies (accessToken, refreshToken) are automatically handled by the browser/http client
Future<ApiResponse<LoginResponse>> loginUser({
  required String email,
  required String password,
}) async {
  try {
    final request = LoginRequest(
      email: email,
      password: password,
    );

    final response = await http.post(
      Uri.parse('$baseUrl/users/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(request.toJson()),
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      final loginResponse = LoginResponse.fromJson(responseData);
      
      // Save access token if provided in response
      if (loginResponse.data.accessToken != null) {
        await _saveAccessToken(loginResponse.data.accessToken!);
      }

      // Handle cookies - extract from Set-Cookie headers if needed
      // Note: http package doesn't automatically handle cookies
      // You may need to use cookie_jar or dio package for automatic cookie handling
      final cookies = response.headers['set-cookie'];
      if (cookies != null) {
        // Extract accessToken and refreshToken from cookies if needed
        // For now, we rely on the accessToken in the response body
      }

      return ApiResponse<LoginResponse>(
        success: true,
        message: responseData['message'] as String?,
        data: loginResponse,
        statusCode: response.statusCode,
      );
    } else {
      return ApiResponse<LoginResponse>(
        success: false,
        message: responseData['message'] as String? ??
            parseError ??
            'Login failed',
        statusCode: response.statusCode,
      );
    }
  } catch (e) {
    return ApiResponse<LoginResponse>(
      success: false,
      message: 'Error logging in: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Get current user information
/// 
/// Requires authentication token
/// Returns ApiResponse with GetUserResponse data on success
Future<ApiResponse<GetUserResponse>> getUser() async {
  try {
    final accessToken = await _getAccessToken();

    if (accessToken == null) {
      return ApiResponse<GetUserResponse>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/me'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        // Also send cookies if using cookie-based auth
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      return ApiResponse<GetUserResponse>(
        success: true,
        message: responseData['message'] as String?,
        data: GetUserResponse.fromJson(responseData),
        statusCode: response.statusCode,
      );
    } else {
      // If unauthorized, clear stored tokens
      if (response.statusCode == 401) {
        await _clearTokens();
      }

      return ApiResponse<GetUserResponse>(
        success: false,
        message: responseData['message'] as String? ??
            parseError ??
            'Failed to fetch user',
        statusCode: response.statusCode,
      );
    }
  } catch (e) {
    return ApiResponse<GetUserResponse>(
      success: false,
      message: 'Error fetching user: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Get all species
Future<ApiResponse<List<Species>>> getAllSpecies() async {
  try {
    final accessToken = await _getAccessToken();

    if (accessToken == null) {
      return ApiResponse<List<Species>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/pets/species'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      final List<dynamic> list = responseData['data'] as List<dynamic>? ?? [];
      final speciesList =
          list.map((e) => Species.fromJson(e as Map<String, dynamic>)).toList();

      return ApiResponse<List<Species>>(
        success: true,
        message: responseData['message'] as String?,
        data: speciesList,
        statusCode: response.statusCode,
      );
    }

    return ApiResponse<List<Species>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to fetch species',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<List<Species>>(
      success: false,
      message: 'Error fetching species: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Get breeds by speciesId (expects speciesId code like PET1001)
Future<ApiResponse<List<Breed>>> getBreedsBySpeciesId(String speciesId) async {
  try {
    final accessToken = await _getAccessToken();

    if (accessToken == null) {
      return ApiResponse<List<Breed>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/pets/breeds/species/$speciesId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      final List<dynamic> list = responseData['data'] as List<dynamic>? ?? [];
      final breeds =
          list.map((e) => Breed.fromJson(e as Map<String, dynamic>)).toList();

      return ApiResponse<List<Breed>>(
        success: true,
        message: responseData['message'] as String?,
        data: breeds,
        statusCode: response.statusCode,
      );
    }

    return ApiResponse<List<Breed>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to fetch breeds',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<List<Breed>>(
      success: false,
      message: 'Error fetching breeds: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Create patient
Future<ApiResponse<Patient>> createPatient({
  required String name,
  required String speciesId,
  File? patientImage, // 👈 image file
  List<String>? breedIds,
  String? gender,
  String? birthDate,
  String? reproductiveStatus,
  dynamic weight,
  List<String>? allergies,
  Map<String, dynamic>? owner,
  String? color,
  String? bloodType,
  String? distinctiveMarks,
  String? microchipCode,
  String? passportId,
  String? insuranceNumber,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse(
        success: false,
        message: 'No access token found',
        statusCode: 401,
      );
    }

    final uri = Uri.parse('$baseUrl/pets/patients');
    final request = http.MultipartRequest('POST', uri);

    // 🔐 Auth
    request.headers['Authorization'] = 'Bearer $accessToken';

    // 🧾 Fields
    request.fields['name'] = name;
    request.fields['species'] = speciesId;

    if (gender != null) request.fields['gender'] = gender;
    if (birthDate != null) request.fields['birthDate'] = birthDate;
    if (reproductiveStatus != null)
      request.fields['reproductiveStatus'] = reproductiveStatus;
    if (weight != null) request.fields['weight'] = weight.toString();
    if (color != null) request.fields['color'] = color;
    if (bloodType != null) request.fields['bloodType'] = bloodType;
    if (distinctiveMarks != null)
      request.fields['distinctiveMarks'] = distinctiveMarks;
    if (microchipCode != null)
      request.fields['microchipCode'] = microchipCode;
    if (passportId != null) request.fields['passportId'] = passportId;
    if (insuranceNumber != null)
      request.fields['insuranceNumber'] = insuranceNumber;

    if (breedIds != null) {
      request.fields['breeds'] = jsonEncode(breedIds);
    }

    if (allergies != null) {
      request.fields['allergies'] = jsonEncode(allergies);
    }

    if (owner != null) {
      request.fields['owner'] = jsonEncode(owner);
    }
    

    // 🖼 IMAGE with better safety and logs
    if (patientImage != null) {
      try {
        final exists = await patientImage.exists();
        if (exists) {
          final fileSize = await patientImage.length();
          print('[createPatient] ✅ Adding patient image file: ${patientImage.path}');
          print('[createPatient] ✅ File size: $fileSize bytes');
          
          // Determine content type from file extension
          String contentType = 'image/jpeg'; // Default
          final extension = patientImage.path.toLowerCase().split('.').last;
          switch (extension) {
            case 'jpg':
            case 'jpeg':
              contentType = 'image/jpeg';
              break;
            case 'png':
              contentType = 'image/png';
              break;
            case 'gif':
              contentType = 'image/gif';
              break;
            case 'webp':
              contentType = 'image/webp';
              break;
          }
          
          final file = await http.MultipartFile.fromPath(
            'patientImage',
            patientImage.path,
            contentType: MediaType.parse(contentType),
          );
          request.files.add(file);
          print('[createPatient] ✅ Image file added successfully');
          print('[createPatient] ✅ MultipartFile length: ${file.length} bytes');
          print('[createPatient] ✅ MultipartFile field: ${file.field}');
          print('[createPatient] ✅ MultipartFile filename: ${file.filename}');
          print('[createPatient] ✅ MultipartFile contentType: ${file.contentType}');
        } else {
          print('[createPatient] ❌ Selected image does not exist: ${patientImage.path}');
        }
      } catch (e, stackTrace) {
        print('[createPatient] ❌ Error adding image file: $e');
        print('[createPatient] ❌ Stack trace: $stackTrace');
      }
    } else {
      print('[createPatient] ℹ️ No image selected');
    }

    // Debug: Log request details
    print('[createPatient] 📤 Sending request with ${request.files.length} file(s)');
    print('[createPatient] 📤 Fields: ${request.fields.keys.toList()}');
    if (request.files.isNotEmpty) {
      for (var file in request.files) {
        print('[createPatient] 📤 File in request: field=${file.field}, filename=${file.filename}, length=${file.length}');
      }
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final responseData = _decodeBody(response);

    print('[createPatient] 📥 Response status: ${response.statusCode}');
    print('[createPatient] 📥 Response body: ${response.body}');
    print('[createPatient] 📥 Decoded data type: ${responseData['data']?.runtimeType}');
    print('[createPatient] 📥 Decoded data: ${responseData['data']}');
    
    // Check if photoUrl is empty when we sent a file
    if (patientImage != null && responseData['data'] is Map) {
      final data = responseData['data'] as Map<String, dynamic>;
      final photoUrl = data['photoUrl'] as String?;
      if (photoUrl == null || photoUrl.isEmpty) {
        print('[createPatient] ⚠️ WARNING: Image was sent but photoUrl is empty in response!');
        print('[createPatient] ⚠️ Backend may not be processing the file upload correctly.');
      } else {
        print('[createPatient] ✅ PhotoUrl received: $photoUrl');
      }
    }

    if (response.statusCode == 201) {
      // Handle case where data might be a Map or already parsed
      dynamic patientData = responseData['data'];
      if (patientData is String) {
        try {
          patientData = jsonDecode(patientData);
        } catch (e) {
          print('[createPatient] ❌ Failed to parse data string: $e');
          return ApiResponse(
            success: false,
            message: 'Invalid response format from server',
            statusCode: response.statusCode,
          );
        }
      }
      
      if (patientData is Map<String, dynamic>) {
        return ApiResponse(
          success: true,
          message: responseData['message'] as String?,
          data: Patient.fromJson(patientData),
          statusCode: 201,
        );
      } else {
        print('[createPatient] ❌ Data is not a Map: ${patientData.runtimeType}');
        return ApiResponse(
          success: false,
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }
    }

    return ApiResponse(
      success: false,
      message: responseData['message'] ?? 'Failed to create patient',
      statusCode: response.statusCode,
    );
  } catch (e, stackTrace) {
    print('[createPatient] Exception: $e');
    print('[createPatient] Stack trace: $stackTrace');
    return ApiResponse(
      success: false,
      message: e.toString(),
      statusCode: 500,
    );
  }
}

/// Get all patients
Future<ApiResponse<List<Patient>>> getAllPatientsApi() async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<List<Patient>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/pets/patients'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    

    if (response.statusCode == 200) {
      final List<dynamic> list = responseData['data'] as List<dynamic>? ?? [];
      

      final patients = list.map((e) {
        if (e is! Map<String, dynamic>) {
          return Patient.fromJson({});
        }

        Map<String, dynamic> patched = Map<String, dynamic>.from(e);

        // Patch species if it's just an id string
        if (patched.containsKey('species')) {
          if (patched['species'] is String) {
            final id = patched['species'] as String;
            patched['species'] = {
              'id': id,
              '_id': id,
              'name': '',
            };
          }
        }

        // Patch breeds if it's a list of strings
        if (patched.containsKey('breeds')) {
          final rawBreeds = patched['breeds'];
          if (rawBreeds is List) {
            patched['breeds'] = rawBreeds.map((b) {
              if (b is String) {
                return {
                  'id': b,
                  '_id': b,
                  'name': '',
                };
              } else if (b is Map<String, dynamic>) {
                return b;
              }
              return {};
            }).toList();
          }
        }

        try {
          final patient = Patient.fromJson(patched);
          return patient;
        } catch (error) {
          rethrow;
        }
      }).toList();

      return ApiResponse<List<Patient>>(
        success: true,
        message: responseData['message'] as String? ??
            'Patients fetched successfully',
        data: patients,
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<List<Patient>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to fetch patients',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<List<Patient>>(
      success: false,
      message: 'Error fetching patients: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Get all clinics
Future<ApiResponse<List<Clinic>>> getAllClinicsApi() async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<List<Clinic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/clinics'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      final List<dynamic> list = responseData['data'] as List<dynamic>? ?? [];
      final clinics = list
          .map((e) => Clinic.fromJson(e as Map<String, dynamic>))
          .toList();

      return ApiResponse<List<Clinic>>(
        success: true,
        message: responseData['message'] as String? ??
            'Clinics fetched successfully',
        data: clinics,
        statusCode: response.statusCode,
      );
    }

    return ApiResponse<List<Clinic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to fetch clinics',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<List<Clinic>>(
      success: false,
      message: 'Error fetching clinics: ${e.toString()}',
      statusCode: 500,
    );
  }
}


/// Get patient by id
Future<ApiResponse<Patient>> getPatientById(String patientId) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Patient>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/pets/patients/$patientId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      Map<String, dynamic> patchedData;
      try {
        patchedData = Map<String, dynamic>.from(responseData['data'] ?? {});

        // Patch species if it's just an id string
        if (patchedData.containsKey('species')) {
          if (patchedData['species'] is String) {
            final id = patchedData['species'] as String;
            patchedData['species'] = {
              'id': id,
              '_id': id,
              'name': '',
            };
          }
        }

        // Patch breeds if it's a list of strings
        if (patchedData.containsKey('breeds')) {
          final rawBreeds = patchedData['breeds'];
          if (rawBreeds is List) {
            patchedData['breeds'] = rawBreeds.map((b) {
              if (b is String) {
                return {
                  'id': b,
                  '_id': b,
                  'name': '',
                };
              } else if (b is Map<String, dynamic>) {
                return b;
              }
              return {};
            }).toList();
          }
        }
      } catch (e) {
        patchedData = {};
      }

      return ApiResponse<Patient>(
        success: true,
        message: responseData['message'] as String? ?? 'Patient fetched successfully',
        data: Patient.fromJson(patchedData),
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<Patient>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to fetch patient',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Patient>(
      success: false,
      message: 'Error fetching patient: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Update patient
Future<ApiResponse<Patient>> updatePatient({
  required String patientId,
  File? patientImage, // 👈 optional new image
  String? name,
  String? speciesId,
  List<String>? breedIds,
  String? gender,
  String? birthDate,
  String? reproductiveStatus,
  dynamic weight,
  List<String>? allergies,
  String? color,
  String? bloodType,
  String? distinctiveMarks,
  String? microchipCode,
  String? passportId,
  String? insuranceNumber,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse(
        success: false,
        message: 'No access token found',
        statusCode: 401,
      );
    }

    final uri = Uri.parse('$baseUrl/pets/patients/$patientId');
    final request = http.MultipartRequest('PUT', uri);

    request.headers['Authorization'] = 'Bearer $accessToken';

    // 🧾 Fields - only send non-null values (backend will keep existing values for null)
    if (name != null && name.isNotEmpty) request.fields['name'] = name;
    if (speciesId != null && speciesId.isNotEmpty) request.fields['species'] = speciesId;
    if (gender != null && gender.isNotEmpty) request.fields['gender'] = gender;
    if (birthDate != null && birthDate.isNotEmpty) request.fields['birthDate'] = birthDate;
    if (reproductiveStatus != null && reproductiveStatus.isNotEmpty)
      request.fields['reproductiveStatus'] = reproductiveStatus;
    if (weight != null) request.fields['weight'] = weight.toString();
    if (color != null && color.isNotEmpty) request.fields['color'] = color;
    if (bloodType != null && bloodType.isNotEmpty) request.fields['bloodType'] = bloodType;
    if (distinctiveMarks != null && distinctiveMarks.isNotEmpty)
      request.fields['distinctiveMarks'] = distinctiveMarks;
    if (microchipCode != null && microchipCode.isNotEmpty)
      request.fields['microchipCode'] = microchipCode;
    if (passportId != null && passportId.isNotEmpty) request.fields['passportId'] = passportId;
    if (insuranceNumber != null && insuranceNumber.isNotEmpty)
      request.fields['insuranceNumber'] = insuranceNumber;

    if (breedIds != null && breedIds.isNotEmpty) {
      request.fields['breeds'] = jsonEncode(breedIds);
    }

    if (allergies != null && allergies.isNotEmpty) {
      request.fields['allergies'] = jsonEncode(allergies);
    }

    // 🖼 IMAGE (optional) - only send if new image is provided
    if (patientImage != null) {
      try {
        final exists = await patientImage.exists();
        if (exists) {
          // Determine content type from file extension
          String contentType = 'image/jpeg'; // Default
          final extension = patientImage.path.toLowerCase().split('.').last;
          switch (extension) {
            case 'jpg':
            case 'jpeg':
              contentType = 'image/jpeg';
              break;
            case 'png':
              contentType = 'image/png';
              break;
            case 'gif':
              contentType = 'image/gif';
              break;
            case 'webp':
              contentType = 'image/webp';
              break;
          }
          
          final file = await http.MultipartFile.fromPath(
            'patientImage',
            patientImage.path,
            contentType: MediaType.parse(contentType),
          );
          request.files.add(file);
        }
      } catch (e) {
        // Silent error handling - if image fails to add, continue without it
      }
    }
    
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final responseData = _decodeBody(response);

    if (response.statusCode == 200) {
      // Handle case where data might be a Map or already parsed
      dynamic patientData = responseData['data'];
      if (patientData is String) {
        try {
          patientData = jsonDecode(patientData);
        } catch (e) {
          return ApiResponse(
            success: false,
            message: 'Invalid response format from server',
            statusCode: response.statusCode,
          );
        }
      }
      
      if (patientData is Map<String, dynamic>) {
        return ApiResponse(
          success: true,
          message: responseData['message'] as String?,
          data: Patient.fromJson(patientData),
          statusCode: 200,
        );
      } else {
        return ApiResponse(
          success: false,
          message: 'Invalid response format from server',
          statusCode: response.statusCode,
        );
      }
    }

    return ApiResponse(
      success: false,
      message: responseData['message'] ?? 'Failed to update patient',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse(
      success: false,
      message: e.toString(),
      statusCode: 500,
    );
  }
}

/// Delete patient by id
Future<ApiResponse<void>> deletePatient(String patientId) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<void>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/pets/patients/$patientId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );

    final responseData = json.decode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return ApiResponse<void>(
        success: true,
        message: responseData['message'] as String? ?? 'Patient deleted successfully',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<void>(
      success: false,
      message: responseData['message'] as String? ?? 'Failed to delete patient',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<void>(
      success: false,
      message: 'Error deleting patient: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Update user by id
Future<ApiResponse<User>> updateUser({
  required String id,
  String? name,
  String? email,
  String? password,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<User>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;
    if (password != null) body['password'] = password;

    final response = await http.put(
      Uri.parse('$baseUrl/users/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
      body: jsonEncode(body),
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      return ApiResponse<User>(
        success: true,
        message: responseData['message'] as String?,
        data: User.fromJson(responseData['user'] ?? responseData['data'] ?? {}),
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<User>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to update user',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<User>(
      success: false,
      message: 'Error updating user: ${e.toString()}',
      statusCode: 500,
    );
  }
}


/// Chnage password
/// Change user password using current (old) and new password.
/// Returns ApiResponse<void> indicating success/failure.
Future<ApiResponse<void>> changePassword({
  required String id,
  required String currentPassword,
  required String newPassword,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<void>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    // POST /users/update-password or similar, sending the current and new password in JSON body
    final response = await http.post(
      Uri.parse('$baseUrl/users/$id/password'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
      body: jsonEncode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      return ApiResponse<void>(
        success: true,
        message: responseData['message'] as String? ?? 'User password updated successfully',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
      return ApiResponse<void>(
        success: false,
        message: responseData['message'] as String? ??
            parseError ??
            'Current password is incorrect.',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 404) {
      return ApiResponse<void>(
        success: false,
        message: responseData['message'] as String? ?? 'User not found.',
        statusCode: response.statusCode,
      );
    }

    return ApiResponse<void>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to update password',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<void>(
      success: false,
      message: 'Error updating user password: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Delete user by id
Future<ApiResponse<void>> deleteUser(String id) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<void>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.delete(
      Uri.parse('$baseUrl/users/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      return ApiResponse<void>(
        success: true,
        message: responseData['message'] as String? ?? 'User deleted successfully',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<void>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to delete user',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<void>(
      success: false,
      message: 'Error deleting user: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Logout user
/// 
/// Clears stored tokens and invalidates FCM token on this device
Future<void> logout() async {
  // Best-effort: invalidate FCM token for this device so it stops receiving pushes
  try {
    final messaging = FirebaseMessaging.instance;
    final currentToken = await messaging.getToken();
    if (currentToken != null) {
      // This only invalidates the local token with FCM; the backend
      // should also mark it inactive via its own logout logic if needed.
      await messaging.deleteToken();
    }
  } catch (e) {
    // Don't block logout if FCM cleanup fails
  }

  await _clearTokens();
}

/// Logout this device via backend route and then clear local session.
///
/// Calls: GET $baseUrl/users/logout-device/:deviceId
Future<ApiResponse<void>> logoutDevice(String deviceId) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<void>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/users/logout-device/$deviceId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      // On success, also perform local logout cleanup (tokens + FCM)
      await logout();
      await _clearLoginDeviceId();
      return ApiResponse<void>(
        success: true,
        message:
            responseData['message'] as String? ?? 'Device logged out successfully',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<void>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to logout device',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<void>(
      success: false,
      message: 'Error logging out device: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Logout current device using stored loginDeviceId if available; otherwise fallback to local logout.
Future<ApiResponse<void>> logoutCurrentDevice() async {
  // Always try to resolve fresh from server (token or device match) to avoid stale IDs
  String? loginDeviceId = await _resolveLoginDeviceIdFromServer();
  if (loginDeviceId == null || loginDeviceId.isEmpty) {
    // fallback to stored if server resolution failed
    loginDeviceId = await _getLoginDeviceId();
  }

  if (loginDeviceId != null && loginDeviceId.isNotEmpty) {
    return logoutDevice(loginDeviceId);
  }

  // Fallback: no device found; return failure so caller can decide next steps
  return ApiResponse<void>(
    success: false,
    message:
        'Device not found on server. Try again after registering notifications or log out locally.',
    statusCode: 404,
  );
}

/// Register/Update FCM Token
/// 
/// Registers or updates the FCM token for push notifications
Future<ApiResponse<Map<String, dynamic>>> registerFCMToken({
  required String token,
  String? deviceId,
  String? deviceName,
  String? platform,
  String? loginDeviceId,
  bool? notificationsEnabled,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.post(
      Uri.parse('$baseUrl/users/fcm-token'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
      body: jsonEncode({
        'token': token,
        if (deviceId != null) 'deviceId': deviceId,
        if (deviceName != null) 'deviceName': deviceName,
        if (platform != null) 'platform': platform,
        if (loginDeviceId != null) 'loginDeviceId': loginDeviceId,
        if (notificationsEnabled != null) 'notificationsEnabled': notificationsEnabled,
      }),
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      // Persist loginDeviceId if backend returns it (top-level or inside fcmTokens)
      String? returnedLoginDeviceId =
          (responseData['data'] as Map<String, dynamic>?)?['loginDeviceId'] as String?;

      if (returnedLoginDeviceId == null || returnedLoginDeviceId.isEmpty) {
        final tokens = responseData['data'] is Map<String, dynamic>
            ? (responseData['data'] as Map<String, dynamic>)['fcmTokens']
            : null;
        if (tokens is List) {
          for (final t in tokens) {
            if (t is Map<String, dynamic>) {
              final matchesToken = t['token'] == token;
              final matchesDeviceId = deviceId != null && t['deviceId'] == deviceId;
              final matchesDeviceName =
                  deviceName != null && t['deviceName'] == deviceName;
              if (matchesToken || matchesDeviceId || matchesDeviceName) {
                final candidate = t['loginDeviceId'] as String?;
                if (candidate != null && candidate.isNotEmpty) {
                  returnedLoginDeviceId = candidate;
                  break;
                }
              }
            }
          }
        }
      }

      if (returnedLoginDeviceId != null && returnedLoginDeviceId.isNotEmpty) {
        await _saveLoginDeviceId(returnedLoginDeviceId);
      }
      return ApiResponse<Map<String, dynamic>>(
        success: true,
        message: responseData['message'] as String? ?? 'Notification enabled successfully',
        data: responseData['data'],
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to enable notification',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error enabling notification: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Record a skipped FCM token for this device (stores device info, disables notifications).
Future<ApiResponse<Map<String, dynamic>>> skipCurrentDeviceFCMToken({
  String? loginDeviceId,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final device = await _getDeviceIdentity();

    final response = await http.post(
      Uri.parse('$baseUrl/users/fcm-token/skip'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
      body: jsonEncode({
        if (device.deviceId != null) 'deviceId': device.deviceId,
        if (device.deviceName != null) 'deviceName': device.deviceName,
        'platform': device.platform,
        if (loginDeviceId != null) 'loginDeviceId': loginDeviceId,
      }),
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      // Persist loginDeviceId if backend returns it
      final returnedLoginDeviceId =
          (responseData['data'] as Map<String, dynamic>?)?['loginDeviceId'] as String?;
      if (returnedLoginDeviceId != null && returnedLoginDeviceId.isNotEmpty) {
        await _saveLoginDeviceId(returnedLoginDeviceId);
      }

      return ApiResponse<Map<String, dynamic>>(
        success: true,
        message: responseData['message'] as String? ?? 'FCM notification skipped and recorded',
        data: responseData['data'],
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to skip notification',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error skipping notification: ${e.toString()}',
      statusCode: 500,
    );
  }
}

// Appointment API Functions

/// Create appointment
Future<ApiResponse<Map<String, dynamic>>> createAppointmentApi({
  required String patientID,
  String? ownerId,
  required String vetclinic,
  required String appointmentType,
  required DateTime preferredDate,
  required String preferredTimeSlot,
  required String problem,
  required String sinceWhen,
  String? urgencyLevel,
  bool? previousTreatmentTaken,
  String? treatmentDetail,
  String? vaccinationStatus,
  List<String>? existingConditions,
  List<String>? currentMedication,
  List<String>? pastSurgeries,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final body = <String, dynamic>{
      'patientID': patientID,
      'vetclinic': vetclinic,
      'appointmentType': appointmentType,
      'preferredDate': preferredDate.toIso8601String(),
      'preferredTimeSlot': preferredTimeSlot,
      'problem': problem,
      'sinceWhen': sinceWhen,
      if (ownerId != null) 'ownerId': ownerId,
      if (urgencyLevel != null) 'urgencyLevel': urgencyLevel,
      if (previousTreatmentTaken != null) 'previousTreatmentTaken': previousTreatmentTaken,
      if (treatmentDetail != null) 'treatmentDetail': treatmentDetail,
      if (vaccinationStatus != null) 'vaccinationStatus': vaccinationStatus,
      if (existingConditions != null) 'existingConditions': existingConditions,
      if (currentMedication != null) 'currentMedication': currentMedication,
      if (pastSurgeries != null) 'pastSurgeries': pastSurgeries,
    };

    final response = await http.post(
      Uri.parse('$baseUrl/appointments'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
      body: jsonEncode(body),
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 201) {
      return ApiResponse<Map<String, dynamic>>(
        success: true,
        message: responseData['message'] as String? ?? 'Appointment created successfully',
        data: responseData['data'] as Map<String, dynamic>?,
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to create appointment',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error creating appointment: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Get all appointments
Future<ApiResponse<List<Map<String, dynamic>>>> getAllAppointmentsApi({
  int? page,
  int? limit,
  String? petId, // ✅ ADD THIS
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final queryParams = <String, String>{};

    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();

    // ✅ ADD THIS
    if (petId != null && petId.isNotEmpty && petId != 'all') {
      queryParams['petId'] = petId;
    }

    final uri = Uri.parse('$baseUrl/appointments')
        .replace(queryParameters: queryParams);

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      final List<dynamic> list =
          responseData['data'] as List<dynamic>? ?? [];

      return ApiResponse<List<Map<String, dynamic>>>(
        success: true,
        message: responseData['message'] ??
            'Appointments fetched successfully',
        data: list.cast<Map<String, dynamic>>(),
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<List<Map<String, dynamic>>>(
      success: false,
      message: responseData['message'] ??
          parseError ??
          'Failed to fetch appointments',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<List<Map<String, dynamic>>>(
      success: false,
      message: 'Error fetching appointments: ${e.toString()}',
      statusCode: 500,
    );
  }
}

// Get appointments by patient ID using the dedicated endpoint
Future<ApiResponse<List<Map<String, dynamic>>>> getAppointmentsByPatientId({
  required String patientId,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    // Use the endpoint: /appointments/patient/:patientId
    final uri = Uri.parse('$baseUrl/appointments/patient/$patientId');

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);

    if (response.statusCode == 200) {
      final List<dynamic> list =
          responseData['data'] as List<dynamic>? ?? [];

      return ApiResponse<List<Map<String, dynamic>>>(
        success: true,
        message: responseData['message'] ??
            'Appointments fetched successfully',
        data: list.cast<Map<String, dynamic>>(),
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<List<Map<String, dynamic>>>(
      success: false,
      message: responseData['message'] ?? 'Failed to fetch appointments',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<List<Map<String, dynamic>>>(
      success: false,
      message: 'Error fetching appointments: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Get appointment by id
Future<ApiResponse<Map<String, dynamic>>> getAppointmentByIdApi(String appointmentId) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/appointments/$appointmentId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      return ApiResponse<Map<String, dynamic>>(
        success: true,
        message: responseData['message'] as String? ?? 'Appointment fetched successfully',
        data: responseData['data'] as Map<String, dynamic>?,
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to fetch appointment',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error fetching appointment: ${e.toString()}',
      statusCode: 500,
    );
  }
}

/// Update appointment
Future<ApiResponse<Map<String, dynamic>>> updateAppointmentApi({
  required String appointmentId,
  String? patientID,
  String? ownerId,
  String? vetclinic,
  String? appointmentType,
  DateTime? preferredDate,
  String? preferredTimeSlot,
  String? problem,
  String? sinceWhen,
  String? urgencyLevel,
  bool? previousTreatmentTaken,
  String? treatmentDetail,
  String? vaccinationStatus,
  List<String>? existingConditions,
  List<String>? currentMedication,
  List<String>? pastSurgeries,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final body = <String, dynamic>{};
    if (patientID != null) body['patientID'] = patientID;
    if (ownerId != null) body['ownerId'] = ownerId;
    if (vetclinic != null) body['vetclinic'] = vetclinic;
    if (appointmentType != null) body['appointmentType'] = appointmentType;
    if (preferredDate != null) body['preferredDate'] = preferredDate.toIso8601String();
    if (preferredTimeSlot != null) body['preferredTimeSlot'] = preferredTimeSlot;
    if (problem != null) body['problem'] = problem;
    if (sinceWhen != null) body['sinceWhen'] = sinceWhen;
    if (urgencyLevel != null) body['urgencyLevel'] = urgencyLevel;
    if (previousTreatmentTaken != null) body['previousTreatmentTaken'] = previousTreatmentTaken;
    if (treatmentDetail != null) body['treatmentDetail'] = treatmentDetail;
    if (vaccinationStatus != null) body['vaccinationStatus'] = vaccinationStatus;
    if (existingConditions != null) body['existingConditions'] = existingConditions;
    if (currentMedication != null) body['currentMedication'] = currentMedication;
    if (pastSurgeries != null) body['pastSurgeries'] = pastSurgeries;

    final response = await http.put(
      Uri.parse('$baseUrl/appointments/$appointmentId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
        'Cookie': 'accessToken=$accessToken',
      },
      body: jsonEncode(body),
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      return ApiResponse<Map<String, dynamic>>(
        success: true,
        message: responseData['message'] as String? ?? 'Appointment updated successfully',
        data: responseData['data'] as Map<String, dynamic>?,
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode == 401) {
      await _clearTokens();
    }

    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to update appointment',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error updating appointment: ${e.toString()}',
      statusCode: 500,
    );
  }
}


// Diary API Functions
// Create diary entry

Future<ApiResponse<Map<String, dynamic>>> createDiaryEntry({
  required String petId,
  required String category,
  String? title,
  String? notes,
  String? service,

  int? integerValue,
  int? decimalValue,
  String? unit,

  // LOCAL FILE PATHS (important)
  List<String> filePaths = const [],

  required String entryDate,
  required String entryTime,
  String visibility = 'public',
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse(
        success: false,
        message: 'No access token found',
        statusCode: 401,
      );
    }

    final uri = Uri.parse('$baseUrl/diary');
    final request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer $accessToken';

    // ---------- Fields ----------
    request.fields['petId'] = petId;
    request.fields['category'] = category;
    request.fields['entryDate'] = entryDate;
    request.fields['entryTime'] = entryTime;
    request.fields['visibility'] = visibility;

    if (title != null && title.isNotEmpty) {
      request.fields['title'] = title;
    }
    if (notes != null && notes.isNotEmpty) {
      request.fields['notes'] = notes;
    }
    if (service != null && service.isNotEmpty) {
      request.fields['service'] = service;
    }

    // ---------- Numeric ----------
    if (['weight', 'temperature', 'water'].contains(category)) {
      // Send numericValue using bracket notation - Express body-parser will create nested object
      // Backend expects: { integer, decimal, unit }
      request.fields['numericValue[integer]'] = (integerValue ?? 0).toString();
      request.fields['numericValue[decimal]'] = (decimalValue ?? 0).toString();
      request.fields['numericValue[unit]'] = unit ?? '';
    }

    // ---------- Files ----------
    // Backend expects single file with field name 'diaryImage'
    // Send only the first file if multiple are provided
    if (filePaths.isNotEmpty) {
      final filePath = filePaths.first;
      try {
        final file = File(filePath);
        final exists = await file.exists();
        if (exists) {
          // Determine content type from file extension
          String contentType = 'image/jpeg';
          final extension = filePath.toLowerCase().split('.').last;
          switch (extension) {
            case 'jpg':
            case 'jpeg':
              contentType = 'image/jpeg';
              break;
            case 'png':
              contentType = 'image/png';
              break;
            case 'gif':
              contentType = 'image/gif';
              break;
            case 'webp':
              contentType = 'image/webp';
              break;
          }
          
          request.files.add(
            await http.MultipartFile.fromPath(
              'diaryImage',
              filePath,
              contentType: MediaType.parse(contentType),
            ),
          );
        }
      } catch (e) {
        // Silent error handling
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final responseData = _decodeBody(response);

    if (response.statusCode == 201) {
      return ApiResponse(
        success: true,
        message: 'Diary created successfully',
        data: responseData['data'],
        statusCode: response.statusCode,
      );
    }

    return ApiResponse(
      success: false,
      message: responseData['message'] ?? 'Failed to create diary',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse(
      success: false,
      message: 'Error creating diary: $e',
      statusCode: 500,
    );
  }
}

// Get diary entry by id
Future<ApiResponse<Map<String, dynamic>>> getDiaryEntryByIdApi(String id) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final response = await http.get(
      Uri.parse('$baseUrl/diary/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );

    final responseData = _decodeBody(response);

    if (response.statusCode == 200) {
      final data = responseData['data'];
      // ----✨ Normalize "files" field urls if present ----
      if (data is Map && data['files'] is List) {
        final filesList = data['files'] as List;
        data['files'] = filesList.map<Map<String, dynamic>>((f) {
          final map = Map<String, dynamic>.from(f);
          map['url'] = '$mediaBaseUrl${map['url']}';
          return map;
        }).toList();
      }
      // --------------------------------------------------
      return ApiResponse<Map<String, dynamic>>(
        success: true,
        message: responseData['message'] ?? 'Diary entry fetched successfully',
        data: data,
        statusCode: 200,
      );
    }

    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: responseData['message'] ?? 'Failed to fetch diary entry',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<Map<String, dynamic>>(
      success: false,
      message: 'Error fetching diary entry',
      statusCode: 500,
    );
  }
}

// Get all diary entries
Future<ApiResponse<List<Map<String, dynamic>>>> getAllDiaryEntriesApi({
  String? petId,
  String? category,
  String? fromDate, // yyyy-MM-dd
  String? toDate,   // yyyy-MM-dd
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    // 🔹 Build query params safely
    final Map<String, String> queryParams = {};
    if (petId != null && petId.isNotEmpty) queryParams['petId'] = petId;
    if (category != null && category.isNotEmpty) {
      queryParams['category'] = category;
    }
    if (fromDate != null && fromDate.isNotEmpty) {
      queryParams['fromDate'] = fromDate;
    }
    if (toDate != null && toDate.isNotEmpty) {
      queryParams['toDate'] = toDate;
    }

    final uri = Uri.parse('$baseUrl/diary')
        .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      final List<dynamic> list = (responseData['data'] as List?) ?? [];

      // ----✨ Normalize "files" URLs for every diary entry ----
      final entries = list.map<Map<String, dynamic>>((entry) {
        final map = Map<String, dynamic>.from(entry as Map);
        if (map['files'] is List) {
          final filesList = map['files'] as List;
          map['files'] = filesList.map<Map<String, dynamic>>((f) {
            final fileMap = Map<String, dynamic>.from(f);
            fileMap['url'] = '$mediaBaseUrl${fileMap['url']}';
            return fileMap;
          }).toList();
        }
        return map;
      }).toList();
      // -------------------------------------------------------

      return ApiResponse<List<Map<String, dynamic>>>(
        success: true,
        message: responseData['message'] ?? 'Diary entries fetched successfully',
        data: entries,
        statusCode: response.statusCode,
      );
    }

    return ApiResponse<List<Map<String, dynamic>>>(
      success: false,
      message: responseData['message'] ?? parseError ?? 'Failed to fetch diary entries',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<List<Map<String, dynamic>>>(
      success: false,
      message: 'Error fetching diary entries: $e',
      statusCode: 500,
    );
  }
}

// Get diary entries by petId and category
Future<ApiResponse<List<Map<String, dynamic>>>> getDiaryEntriesByPetIdAndCategoryApi({
  String? petId,
  String? category,
  String? fromDate, // yyyy-MM-dd
  String? toDate,   // yyyy-MM-dd
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: 'No access token found. Please login again.',
        statusCode: 401,
      );
    }

    final queryParams = <String, String>{};
    if (petId != null && petId.isNotEmpty) queryParams['petId'] = petId;
    if (category != null && category.isNotEmpty) queryParams['category'] = category;
    if (fromDate != null && fromDate.isNotEmpty) queryParams['fromDate'] = fromDate;
    if (toDate != null && toDate.isNotEmpty) queryParams['toDate'] = toDate;

    final uri = Uri.parse('$baseUrl/diary').replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
    );

    final responseData = _decodeBody(response);
    final parseError = responseData['parseError'] as String?;

    if (response.statusCode == 200) {
      final List<dynamic> list = responseData['data'] as List<dynamic>? ?? [];

      // ----✨ Normalize "files" URLs for every diary entry ----
      final diaryEntries = list.map<Map<String, dynamic>>((entry) {
        final map = Map<String, dynamic>.from(entry as Map);
        if (map['files'] is List) {
          final filesList = map['files'] as List;
          map['files'] = filesList.map<Map<String, dynamic>>((f) {
            final fileMap = Map<String, dynamic>.from(f);
            fileMap['url'] = '$mediaBaseUrl${fileMap['url']}';
            return fileMap;
          }).toList();
        }
        return map;
      }).toList();
      // -------------------------------------------------------

      return ApiResponse<List<Map<String, dynamic>>>(
        success: true,
        message: responseData['message'] as String? ?? 'Diary entries fetched successfully',
        data: diaryEntries,
        statusCode: response.statusCode,
      );
    }

    // Added: Always return ApiResponse, even if not 200
    return ApiResponse<List<Map<String, dynamic>>>(
      success: false,
      message: responseData['message'] as String? ??
          parseError ??
          'Failed to fetch diary entries',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse<List<Map<String, dynamic>>>(
      success: false,
      message: 'Error fetching diary entries: ${e.toString()}',
      statusCode: 500,
    );
  }
}

Future<ApiResponse<void>> deleteDiaryById(String diaryId) async {
  try {
    final uri = Uri.parse('$baseUrl/diary/$diaryId');

    final response = await http.delete(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${await _getAccessToken()}',
      },
    );

    final Map<String, dynamic> body = jsonDecode(response.body);

    if (response.statusCode == 200 && body['success'] == true) {
      return ApiResponse(
        success: true,
        message: body['message'] ?? 'Diary entry deleted successfully',
      );
    }

    return ApiResponse(
      success: false, statusCode: response.statusCode,
      message: body['message'] ?? 'Failed to delete diary entry',
    );
  } catch (e) {
    return ApiResponse(
      success: false,
      message: 'Something went wrong while deleting diary',
      statusCode: 500,
    );
  }
}

// Update diary entry
Future<ApiResponse<Map<String, dynamic>>> updateDiaryEntryById({
  required String diaryId,

  String? title,
  String? notes,
  String? service,

  int? integerValue,
  int? decimalValue,
  String? unit,

  // LOCAL FILE PATHS
  List<String> filePaths = const [],

  String? entryDate,
  String? entryTime,
  String? visibility,
}) async {
  try {
    final accessToken = await _getAccessToken();
    if (accessToken == null) {
      return ApiResponse(
        success: false,
        message: 'No access token found',
        statusCode: 401,
      );
    }

    final uri = Uri.parse('$baseUrl/diary/$diaryId');
    final request = http.MultipartRequest('PUT', uri);

    request.headers['Authorization'] = 'Bearer $accessToken';

    // ---------- Fields ----------
    if (title != null) request.fields['title'] = title;
    if (notes != null) request.fields['notes'] = notes;
    if (service != null) request.fields['service'] = service;
    if (entryDate != null) request.fields['entryDate'] = entryDate;
    if (entryTime != null) request.fields['entryTime'] = entryTime;
    if (visibility != null) request.fields['visibility'] = visibility;

    // ---------- Numeric ----------
    if (integerValue != null || decimalValue != null || unit != null) {
      // Send numericValue using bracket notation - Express body-parser will create nested object
      // Backend expects: { integer, decimal, unit }
      request.fields['numericValue[integer]'] = (integerValue ?? 0).toString();
      request.fields['numericValue[decimal]'] = (decimalValue ?? 0).toString();
      request.fields['numericValue[unit]'] = unit ?? '';
    }

    // ---------- Files ----------
    // Backend expects single file with field name 'diaryImage'
    // Send only the first file if multiple are provided
    if (filePaths.isNotEmpty) {
      final filePath = filePaths.first;
      try {
        final file = File(filePath);
        final exists = await file.exists();
        if (exists) {
          // Determine content type from file extension
          String contentType = 'image/jpeg';
          final extension = filePath.toLowerCase().split('.').last;
          switch (extension) {
            case 'jpg':
            case 'jpeg':
              contentType = 'image/jpeg';
              break;
            case 'png':
              contentType = 'image/png';
              break;
            case 'gif':
              contentType = 'image/gif';
              break;
            case 'webp':
              contentType = 'image/webp';
              break;
          }
          
          request.files.add(
            await http.MultipartFile.fromPath(
              'diaryImage',
              filePath,
              contentType: MediaType.parse(contentType),
            ),
          );
        }
      } catch (e) {
        // Silent error handling
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final responseData = _decodeBody(response);

    if (response.statusCode == 200) {
      return ApiResponse(
        success: true,
        message: 'Diary updated successfully',
        data: responseData['data'],
        statusCode: response.statusCode,
      );
    }

    return ApiResponse(
      success: false,
      message: responseData['message'] ?? 'Failed to update diary',
      statusCode: response.statusCode,
    );
  } catch (e) {
    return ApiResponse(
      success: false,
      message: 'Error updating diary: $e',
      statusCode: 500,
    );
  }
}
