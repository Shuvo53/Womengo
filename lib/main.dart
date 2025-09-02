import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart'; // Ensure Firebase options are correctly configured for your app
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/map_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/splash_screen.dart'; // Ensure this file exists with correct path
import 'screens/account_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/admin_panel_screen.dart';
import 'screens/admin_auth_screen.dart';
import 'screens/admin_test_screen.dart';
import 'drawer/settings_page.dart';
import 'drawer/about_us_page.dart';
import 'drawer/faqs_page.dart';
import 'drawer/activity_page.dart';
import 'screens/chat_room_screen.dart';
import 'screens/user_profile_screen.dart';
import 'screens/emergency_call_screen.dart';
import 'screens/ai_safety_dashboard_screen.dart';
import 'services/chat_service.dart';

// Background message handler - must be a top-level function
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print('Handling a background message: ${message.messageId}');
  print('Message data: ${message.data}');
  print('Message notification: ${message.notification?.title}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("Firebase initialized successfully");
    
    // Set up background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    
    // Initialize chat service
    final chatService = ChatService();
    await chatService.initializeMessaging();
    
    runApp(MyApp());
  } catch (e) {
    print("Firebase initialization error: $e");
    // Run app even if Firebase fails
    runApp(MyApp());
  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Womengo',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: '/', // Splash screen as the starting route
      routes: {
        '/': (context) => SplashScreen(),
        '/signup': (context) => SignUpScreen(),
        '/auth': (context) => AuthScreen(),
        '/home': (context) => MainNavigationScreen(),
        '/map': (context) => MapScreen(),
        '/account': (context) => AccountScreen(),
        '/admin': (context) => AdminPanelScreen(),
        '/admin_auth': (context) => AdminAuthScreen(),
        '/admin_test': (context) => AdminTestScreen(),
        '/settings': (context) => SettingsPage(),
        '/about_us': (context) => AboutUsPage(),
        '/faqs': (context) => FAQsPage(),
        '/activity': (context) => ActivityPage(),
        '/chat_room': (context) => ChatRoomScreen(),
        '/emergency-call': (context) => EmergencyCallScreen(),
        '/ai_dashboard': (context) => AISafetyDashboardScreen(),
        '/user_profile': (context) => Scaffold(
              appBar: AppBar(title: Text('User Profile')),
              body: Center(child: Text('User Profile Placeholder')),
            ),
      },
    );
  }
}
