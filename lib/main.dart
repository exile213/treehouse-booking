import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Verify Firebase is properly configured
    _verifyFirebaseConfiguration();
  } catch (e) {
    // Handle Firebase initialization error
    debugPrint('Firebase initialization error: $e');
    // Show error in console for debugging
    if (e.toString().contains('YOUR_') || e.toString().contains('placeholder')) {
      debugPrint('');
      debugPrint('⚠️  FIREBASE CONFIGURATION ERROR ⚠️');
      debugPrint('Firebase is not properly configured!');
      debugPrint('Please run: flutterfire configure');
      debugPrint('Or manually update lib/firebase_options.dart with your Firebase credentials');
      debugPrint('');
    }
  }
  
  runApp(const MyApp());
}

void _verifyFirebaseConfiguration() {
  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    final apiKey = options.apiKey;
    final projectId = options.projectId;
    
    // Check if placeholder values are still present
    if (apiKey.contains('YOUR_') || 
        projectId.contains('YOUR_') ||
        apiKey.isEmpty ||
        projectId.isEmpty) {
      debugPrint('');
      debugPrint('⚠️  FIREBASE CONFIGURATION WARNING ⚠️');
      debugPrint('Firebase options contain placeholder values!');
      debugPrint('Please run: flutterfire configure');
      debugPrint('This will generate proper Firebase configuration.');
      debugPrint('');
    }
  } catch (e) {
    debugPrint('Error verifying Firebase configuration: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Booking Tree',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9C27B0), // Purple accent
          primary: const Color(0xFFE1BEE7), // Light purple
          secondary: const Color(0xFF9C27B0), // Purple accent
          surface: Colors.white,
          background: Colors.white,
        ),
        primaryColor: const Color(0xFFE1BEE7),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE1BEE7),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Show loading indicator while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // If user is authenticated, show HomeScreen
        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // If user is not authenticated, show LoginScreen
        return const LoginScreen();
      },
    );
  }
}
