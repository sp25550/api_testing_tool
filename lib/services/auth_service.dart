import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // CURRENT USER
  User? get currentUser => _auth.currentUser;

  // AUTH STATE
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // SIGN UP
  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // LOGIN
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // GOOGLE SIGN IN
  Future<UserCredential> signInWithGoogle() async {
    GoogleAuthProvider googleProvider = GoogleAuthProvider();
    googleProvider.addScope('email');
    return await _auth.signInWithPopup(googleProvider);
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}