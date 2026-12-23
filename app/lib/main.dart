import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'glass.dart';

import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/history_service.dart';
import 'services/image_text_reader.dart';

/// Local testing: flutter run --dart-define=USE_FIREBASE_EMULATORS=true
const _useEmulators = bool.fromEnvironment('USE_FIREBASE_EMULATORS');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  if (kDebugMode && _useEmulators) {
    await FirebaseAuth.instance.useAuthEmulator('10.0.2.2', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('10.0.2.2', 8080);
  }

  final auth = FirebaseAuthService();
  runApp(
    VerifyApp(
      auth: auth,
      api: ApiClient(getToken: auth.token),
      history: FirestoreHistoryService(),
      images: MlKitImageTextReader(),
    ),
  );
}

class VerifyApp extends StatelessWidget {
  const VerifyApp({
    super.key,
    required this.auth,
    required this.api,
    required this.history,
    required this.images,
  });

  final AuthService auth;
  final ApiClient api;
  final HistoryService history;
  final ImageTextReader images;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VeriFy',
      debugShowCheckedModeBanner: false,
      theme: verifyTheme(),
      home: StreamBuilder<AuthUser?>(
        stream: auth.changes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const WavePage(
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final user = snapshot.data;
          return user == null
              ? LoginScreen(auth: auth)
              : HomeScreen(
                  key: ValueKey(user.uid),
                  user: user,
                  auth: auth,
                  api: api,
                  history: history,
                  images: images,
                );
        },
      ),
    );
  }
}
