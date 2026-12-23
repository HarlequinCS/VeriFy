import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'screens/status_screen.dart';
import 'services/api_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = false;
  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } on Exception catch (e) {
    debugPrint('Firebase failed to start: $e');
  }

  runApp(VerifyApp(api: ApiClient(), firebaseReady: firebaseReady));
}

class VerifyApp extends StatelessWidget {
  const VerifyApp({super.key, required this.api, required this.firebaseReady});

  final ApiClient api;
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VeriFy',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: StatusScreen(api: api, firebaseReady: firebaseReady),
    );
  }
}
