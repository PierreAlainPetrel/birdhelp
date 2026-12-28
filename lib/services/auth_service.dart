import 'dart:convert';

import 'package:birdhelp/config.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static GoTrueClient get _auth => Supabase.instance.client.auth;

  static Session? get session => _auth.currentSession;
  static String get email => _auth.currentUser?.email ?? "";
  static Stream<AuthState> get changes => _auth.onAuthStateChange;

  /// Renvoie `false` si un compte existe déjà avec cette adresse.
  static Future<bool> signUp(String email, String password) async {
    final response = await _auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: authRedirectUrl,
    );
    // Supabase ne signale pas l'erreur : il renvoie un compte sans identité.
    return response.user?.identities?.isNotEmpty ?? false;
  }

  static Future<void> signIn(String email, String password) =>
      _auth.signInWithPassword(email: email, password: password);

  static Future<void> resendConfirmation(String email) => _auth.resend(
    type: OtpType.signup,
    email: email,
    emailRedirectTo: authRedirectUrl,
  );

  static Future<void> sendPasswordReset(String email) =>
      _auth.resetPasswordForEmail(email, redirectTo: authRedirectUrl);

  static Future<void> updatePassword(String password) =>
      _auth.updateUser(UserAttributes(password: password));

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  /// Google reçoit l'empreinte du nonce et la place dans le jeton ; Supabase
  /// reçoit l'original et vérifie que les deux correspondent.
  static final String _googleNonce = _auth.generateRawNonce();

  static Future<void>? _googleReady;

  static Future<void> _initGoogle() =>
      _googleReady ??= GoogleSignIn.instance.initialize(
        clientId: _isIos ? googleIosClientId : null,
        serverClientId: googleWebClientId,
        nonce: sha256.convert(utf8.encode(_googleNonce)).toString(),
      );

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
    await _auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: account.authentication.idToken!,
      nonce: _googleNonce,
    );
    return true;
  }

  static Future<void> signOut() async {
    final withGoogle = _auth.currentUser?.appMetadata["provider"] == "google";
    await _auth.signOut(scope: SignOutScope.local);
    if (!withGoogle) return;
    await _initGoogle();
    await GoogleSignIn.instance.signOut();
  }

  /// Message affichable pour une erreur de connexion.
  static String message(AuthException error) => switch (error.code) {
    "invalid_credentials" => "Adresse mail ou mot de passe incorrect",
    "email_not_confirmed" => "Confirmez d'abord votre adresse mail",
    "weak_password" => "Mot de passe trop faible",
    "same_password" => "Choisissez un mot de passe différent de l'ancien",
    "email_address_invalid" => "Adresse mail refusée",
    "otp_expired" => "Ce lien a expiré : demandez-en un nouveau",
    "over_email_send_rate_limit" ||
    "over_request_rate_limit" => "Trop de demandes : réessayez plus tard",
    _ when error is AuthRetryableFetchException =>
      "Impossible de joindre le serveur. Vérifiez votre connexion.",
    _ => "La demande a échoué. Réessayez.",
  };
}
