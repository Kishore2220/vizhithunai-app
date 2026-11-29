import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firestore_service.dart';

/// Mobile-number + password login is implemented with Firebase Email/Password
/// auth using a synthetic e-mail (<number>@vizhithunai.app). This avoids SMS
/// OTP costs during development. Google Sign-In is also supported.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _db = FirestoreService();

  User? get user => _auth.currentUser;
  Stream<User?> get authChanges => _auth.authStateChanges();

  String _email(String phone) => '${phone.trim()}@vizhithunai.app';

  Future<void> signUp(String name, String phone, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: _email(phone), password: password);
    await cred.user!.updateDisplayName(name);
    await _db.createUserProfile(cred.user!.uid, name: name, phone: phone);
  }

  Future<void> login(String phone, String password) async {
    await _auth.signInWithEmailAndPassword(
        email: _email(phone), password: password);
  }

  Future<bool> signInWithGoogle() async {
    final g = await GoogleSignIn().signIn();
    if (g == null) return false;
    final ga = await g.authentication;
    final cred = GoogleAuthProvider.credential(
        accessToken: ga.accessToken, idToken: ga.idToken);
    final res = await _auth.signInWithCredential(cred);
    if (res.additionalUserInfo?.isNewUser ?? false) {
      await _db.createUserProfile(res.user!.uid,
          name: res.user!.displayName ?? 'Passenger', phone: '');
    }
    return true;
  }

  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }
}
