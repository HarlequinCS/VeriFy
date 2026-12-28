import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'glass.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/history_service.dart';
import 'services/image_text_reader.dart';
import 'services/services.dart';
import 'services/share_receiver.dart';
import 'settings.dart';

/// Local testing: flutter run --dart-define=USE_FIREBASE_EMULATORS=true
const _useEmulators = bool.fromEnvironment('USE_FIREBASE_EMULATORS');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await settings.load();

  final crashes = FirebaseCrashlytics.instance;
  await crashes.setCrashlyticsCollectionEnabled(kReleaseMode);
  if (kReleaseMode) {
    FlutterError.onError = crashes.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashes.recordError(error, stack, fatal: true);
      return true;
    };
  }
  if (kDebugMode && _useEmulators) {
    await FirebaseAuth.instance.useAuthEmulator('10.0.2.2', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('10.0.2.2', 8080);
  }

  final auth = FirebaseAuthService();
  final share = ShareReceiver();
  runApp(
    VerifyApp(
      services: Services(
        auth: auth,
        api: ApiClient(getToken: auth.token),
        history: FirestoreHistoryService(),
        images: MlKitImageTextReader(),
        share: share,
      ),
    ),
  );
  await share.start();
}

class VerifyApp extends StatelessWidget {
  const VerifyApp({super.key, required this.services});

  final Services services;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => MaterialApp(
      title: 'VeriFy',
      debugShowCheckedModeBanner: false,
      theme: verifyTheme(Brightness.light),
      darkTheme: verifyTheme(Brightness.dark),
      themeMode: settings.theme,
      locale: settings.language == null ? null : Locale(settings.language!),
      supportedLocales: const [Locale('en'), Locale('ms')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        if (!settings.largeText) return child!;
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(media.textScaler.scale(1) * 1.25),
          ),
          child: child!,
        );
      },
      home: settings.welcomed
          ? _Gate(services: services)
          : const WelcomeScreen(),
    ),
  );
}

/// Shows the login screen or the app.
class _Gate extends StatefulWidget {
  const _Gate({required this.services});

  final Services services;

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  late final _changes = widget.services.auth.changes;

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthUser?>(
    stream: _changes,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const WavePage(
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final user = snapshot.data;
      return user == null
          ? LoginScreen(auth: widget.services.auth)
          : HomeScreen(
              key: ValueKey(user.uid),
              user: user,
              services: widget.services,
            );
    },
  );
}
