import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // =======================
  // SIGN UP (WITH USERNAME)
  // =======================
  Future<User?> signup(String email, String password, String username) async {
    if (email.isEmpty || password.isEmpty) {
      throw FirebaseAuthException(
          code: 'missing-fields', message: 'Email and password cannot be empty');
    }

    try {
      UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Set username (display name)
      await userCredential.user!.updateDisplayName(username);
      await userCredential.user!.reload();

      return _auth.currentUser;
    } on FirebaseAuthException catch (e) {
      print("Signup Error: ${e.code}");
      print("Message: ${e.message}");
      throw e;
    } catch (e) {
      print("Other Signup Error: $e");
      throw Exception('Signup failed');
    }
  }

  // =======================
  // LOGIN
  // =======================
  Future<User?> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      throw FirebaseAuthException(
          code: 'missing-fields', message: 'Email and password cannot be empty');
    }

    try {
      UserCredential userCredential =
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print("Login Error: ${e.code}");
      print("Message: ${e.message}");
      throw e; // Forward exception
    } catch (e) {
      print("Other Login Error: $e");
      throw Exception('Login failed');
    }
  }

  // =======================
  // FORGOT PASSWORD
  // =======================
  Future<bool> resetPassword(String email) async {
    if (email.isEmpty) return false;

    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } on FirebaseAuthException catch (e) {
      print("Reset Password Error: ${e.code}");
      print("Message: ${e.message}");
      return false;
    } catch (e) {
      print("Other Reset Error: $e");
      return false;
    }
  }

  // =======================
  // SIGN OUT
  // =======================
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print("Sign Out Error: $e");
    }
  }

  // =======================
  // GET CURRENT USER
  // =======================
  User? getCurrentUser() {
    return _auth.currentUser;
  }
}