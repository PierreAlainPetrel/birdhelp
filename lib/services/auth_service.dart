import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static Future<void>? _googleReady;

  static Future<void> _initGoogle() =>
      _googleReady ??= GoogleSignIn.instance.initialize();

  /// Renvoie `false` si l'utilisateur a annulé.
  static Future<bool> signInWithGoogle() async {
    await _initGoogle();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }
    await FirebaseAuth.instance.signInWithCredential(
      GoogleAuthProvider.credential(idToken: account.authentication.idToken),
    );
    return true;
  }

  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    await _initGoogle();
    await GoogleSignIn.instance.signOut();
  }
}
