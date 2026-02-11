import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'splash_screen/logo_screen.dart';
import 'splash_screen/splash_screen.dart';
import 'main_screen/home_screen.dart';
import 'login/signup_screen.dart';
import 'login/login_screen.dart';
import 'notification_permission/notification_permission_screen.dart';
import 'generated/l10n.dart';
import 'generated/l10n_en.dart';
import 'generated/l10n_es.dart';
import 'notifications/local_notification_helper.dart';

const String fontFamily = "Poppins";

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized in background isolate
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  } catch (e) {
    // Firebase initialization failed, but app can still run
    debugPrint('Firebase initialization error: $e');
  }

  // Initialize local notifications for foreground display
  await LocalNotificationHelper.init();
  
  // Set system UI overlay style for white status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static void setLocale(BuildContext context, Locale locale) {
    final _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.updateLocale(locale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  @override
  void initState() {
    super.initState();

    // Handle messages while app is in foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('onMessage received: ${message.messageId}, data=${message.data}');
      final notification = message.notification;

      if (notification != null) {
        debugPrint(
            'Showing local notification: ${notification.title} - ${notification.body}');
        LocalNotificationHelper.showSimpleNotification(
          title: notification.title ?? 'Notification',
          body: notification.body ?? '',
        );
      } else {
        debugPrint('onMessage notification is null (data-only message), not showing banner');
      }
    });
  }

  void updateLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    final effectiveLocale = _locale ?? WidgetsBinding.instance.platformDispatcher.locale;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: effectiveLocale.languageCode == 'es' ? SEs().appTitle : SEn().appTitle,
      locale: _locale,

      theme: ThemeData.light().copyWith(
        textTheme: TextTheme(
          bodyLarge: TextStyle(fontFamily: fontFamily),
          bodyMedium: TextStyle(fontFamily: fontFamily),
          bodySmall: TextStyle(fontFamily: fontFamily),
          titleLarge: TextStyle(fontFamily: fontFamily),
          titleMedium: TextStyle(fontFamily: fontFamily),
          titleSmall: TextStyle(fontFamily: fontFamily),
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),

      // FORCE LIGHT MODE 🔥🔥🔥
      darkTheme: ThemeData.light(),
      themeMode: ThemeMode.light,

      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,

      initialRoute: "/logo",

      routes: {
        "/logo": (_) => const LogoScreen(),
        "/splash": (_) => const SplashScreen(),
        "/login": (_) => const LoginScreen(),
        "/signup": (_) => const SignUpScreen(),
        "/notification-permission": (_) => const NotificationPermissionScreen(),
        "/home": (_) => const HomeScreen(),
      },
    );
  }
}
