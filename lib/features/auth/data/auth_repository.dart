import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

abstract interface class AuthRepository {
  Stream<User?> authState();
  Future<void> signIn(String email, String password);
  Future<void> register(
      String username, String email, String password, bool news);
  Future<void> google();
  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this.auth, this.functions);
  final FirebaseAuth auth;
  final FirebaseFunctions functions;
  @override
  Stream<User?> authState() => auth.authStateChanges();
  @override
  Future<void> signIn(String email, String password) async {
    var resolved = email.trim();
    if (!resolved.contains('@')) {
      final result = await functions
          .httpsCallable('resolveLogin')
          .call({'username': resolved});
      resolved = (result.data as Map)['email'] as String;
    }
    await auth.signInWithEmailAndPassword(email: resolved, password: password);
  }

  @override
  Future<void> register(
      String username, String email, String password, bool news) async {
    final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    try {
      await functions
          .httpsCallable('claimUsername')
          .call({'username': username, 'receiveNews': news});
    } catch (_) {
      await credential.user?.delete();
      rethrow;
    }
  }

  @override
  Future<void> google() async {
    final account = await GoogleSignIn().signIn();
    if (account == null) return;
    final tokens = await account.authentication;
    await auth.signInWithCredential(GoogleAuthProvider.credential(
        accessToken: tokens.accessToken, idToken: tokens.idToken));
  }

  @override
  Future<void> signOut() => auth.signOut();
}
