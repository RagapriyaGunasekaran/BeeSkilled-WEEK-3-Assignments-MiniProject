import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/auth_screen.dart';

void main() async {
  // Ensures all native engine bindings are active before initializing async packages
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with your actual Web configuration credentials
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDJV1k41CeunJLiNnG40frHUP2Qw5qY9Hk",
      authDomain: "news-app-2aeeb.firebaseapp.com",
      projectId: "news-app-2aeeb",
      storageBucket: "news-app-2aeeb.firebasestorage.app",
      messagingSenderId: "637693706733",
      appId: "1:637693706733:web:0a7a6cc434ca79b98067e4",
      measurementId: "G-8CEBTYEZDK",
    ),
  ); 
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'News App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        // Core background theme matching your retro preference
        scaffoldBackgroundColor: const Color(0xFFEFE6DD), // Cream Vanilla
        primaryColor: const Color(0xFF9A0002),           // Cherry Cola
      ),
      home: const AuthScreen(),
    );
  }
}