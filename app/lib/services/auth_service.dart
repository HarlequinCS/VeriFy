import 'package:firebase_auth/firebase_auth.dart';

import '../settings.dart';

class AuthUser {
  const AuthUser(
    this.uid,
    this.email, {
    this.emailVerified = true,
    this.createdAt,
  });

  final String uid;
  final String email;
  final bool emailVerified;
  final DateTime? createdAt;
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;
}

abstract class AuthService {
  Stream<AuthUser?> get changes;
  Future<String?> token();
  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> resetPassword(String email);
  Future<void> sendVerification();

  /// Asks Firebase again whether the email is verified.
  Future<bool> checkVerified();
  Future<void> changePassword(String current, String replacement);

  /// Sends a link to the new address. The email changes once it is opened.
  Future<void> changeEmail(String password, String email);

  /// Proves who is using the phone before something permanent.
  Future<void> confirmPassword(String password);
  Future<void> deleteLogin();
  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  final _auth = FirebaseAuth.instance;

  @override
  late final Stream<AuthUser?> changes = _auth.userChanges().map(
    (user) => user == null
        ? null
        : AuthUser(
            user.uid,
            user.email ?? '',
            emailVerified: user.emailVerified,
            createdAt: user.metadata.creationTime,
          ),
  );

  @override
  Future<String?> token() async {
    try {
      return await _auth.currentUser?.getIdToken();
    } on FirebaseAuthException catch (e) {
      // Changing the email or password ends older logins.
      const ended = {
        'user-token-expired',
        'invalid-user-token',
        'user-disabled',
        'user-not-found',
      };
      if (ended.contains(e.code)) await _auth.signOut();
      return null;
    }
  }

  @override
  Future<void> signIn(String email, String password) => _guard(
    () => _auth.signInWithEmailAndPassword(email: email, password: password),
  );

  @override
  Future<void> register(String email, String password) => _guard(() async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    try {
      await sendVerification();
    } on AuthFailure {
      // The account exists. The app offers to send the email again.
    }
  });

  @override
  Future<void> resetPassword(String email) => _guard(() async {
    await _auth.setLanguageCode(settings.isMalay ? 'ms' : 'en');
    await _auth.sendPasswordResetEmail(email: email);
  });

  @override
  Future<void> sendVerification() => _guard(() async {
    await _auth.setLanguageCode(settings.isMalay ? 'ms' : 'en');
    await _auth.currentUser?.sendEmailVerification();
  });

  @override
  Future<bool> checkVerified() async {
    await _guard(() async => _auth.currentUser?.reload());
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) return false;
    // The server reads this from the token, so an old one won't do.
    await _guard(() => user.getIdToken(true));
    return true;
  }

  @override
  Future<void> changePassword(String current, String replacement) async {
    await confirmPassword(current);
    await _guard(() async => _auth.currentUser?.updatePassword(replacement));
  }

  @override
  Future<void> changeEmail(String password, String email) async {
    await confirmPassword(password);
    await _guard(() async {
      await _auth.setLanguageCode(settings.isMalay ? 'ms' : 'en');
      await _auth.currentUser?.verifyBeforeUpdateEmail(email);
    });
  }

  @override
  Future<void> confirmPassword(String password) => _guard(() async {
    final user = _auth.currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: password),
    );
    await user.getIdToken(true);
  });

  @override
  Future<void> deleteLogin() => _guard(() async => _auth.currentUser?.delete());

  @override
  Future<void> signOut() => _auth.signOut();

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(switch (e.code) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' => say(
          'The email or password is incorrect.',
          'E-mel atau kata laluan tidak betul.',
        ),
        'email-already-in-use' => say(
          'This email already has an account.',
          'E-mel ini sudah mempunyai akaun.',
        ),
        'weak-password' => say(
          'Choose a stronger password.',
          'Pilih kata laluan yang lebih kuat.',
        ),
        'invalid-email' => say(
          'Enter a valid email address.',
          'Masukkan alamat e-mel yang sah.',
        ),
        'user-disabled' => say(
          'This account has been blocked.',
          'Akaun ini telah disekat.',
        ),
        'too-many-requests' => say(
          'Too many attempts. Please wait and try again.',
          'Terlalu banyak cubaan. Sila tunggu dan cuba lagi.',
        ),
        'network-request-failed' => say(
          'Check your internet connection.',
          'Semak sambungan internet anda.',
        ),
        _ => say(
          'Something went wrong. Please try again.',
          'Ada masalah. Sila cuba lagi.',
        ),
      });
    }
  }
}
