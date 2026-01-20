// lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart'; // Required for MultiProvider
import 'firebase_options.dart';
import 'app.dart'; 
import 'data/auth/web3auth_service.dart'; // Import your service
import 'providers/auth_provider.dart';     // Import your provider

Future<void> main() async {
  // 1. Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 3. Initialize Web3Auth Service
  final authService = Web3AuthService();
  await authService.init();

  // 4. Run App with Providers
  runApp(
    MultiProvider(
      providers: [
        // This makes AuthProvider available throughout your entire app
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // In the future, you can add AdminProvider or BlockchainProvider here
      ],
      child: const ZentifyApp(), 
    ),
  );
}