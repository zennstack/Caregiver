import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/device_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Auth State ──────────────────────────────────────────────
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  bool get isSignedIn => currentUser != null;

  // ── Sign Up ─────────────────────────────────────────────────
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await credential.user?.updateDisplayName(displayName.trim());

    // Create Firestore profile
    await _firestore
        .collection('users')
        .doc(credential.user!.uid)
        .set(CaregiverModel(
          uid: credential.user!.uid,
          email: email.trim(),
          displayName: displayName.trim(),
          createdAt: DateTime.now(),
        ).toFirestore());

    return credential;
  }

  // ── Sign In ─────────────────────────────────────────────────
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async =>
      _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

  // ── Sign Out ────────────────────────────────────────────────
  Future<void> signOut() => _auth.signOut();

  // ── Password Reset ──────────────────────────────────────────
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  // ── Caregiver Profile ───────────────────────────────────────
  Future<CaregiverModel?> getCaregiverProfile() async {
    if (currentUser == null) return null;
    final doc = await _firestore.collection('users').doc(currentUser!.uid).get();
    if (!doc.exists) return null;
    return CaregiverModel.fromFirestore(doc);
  }

  Stream<CaregiverModel?> caregiverProfileStream() {
    if (currentUser == null) return const Stream.empty();
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .snapshots()
        .map((doc) => doc.exists ? CaregiverModel.fromFirestore(doc) : null);
  }

  // ── Update Profile ──────────────────────────────────────────
  Future<void> updateProfile({
    String? displayName,
    String? phoneNumber,
  }) async {
    if (currentUser == null) return;
    final updates = <String, dynamic>{};
    if (displayName != null) {
      updates['displayName'] = displayName;
      await currentUser!.updateDisplayName(displayName);
    }
    if (phoneNumber != null) updates['phoneNumber'] = phoneNumber;
    if (updates.isNotEmpty) {
      await _firestore.collection('users').doc(currentUser!.uid).update(updates);
    }
  }

  // ── Error Message Helper ────────────────────────────────────
  static String friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found': return 'No account found with this email.';
      case 'wrong-password': return 'Incorrect password. Please try again.';
      case 'email-already-in-use': return 'This email is already registered.';
      case 'weak-password': return 'Password must be at least 6 characters.';
      case 'invalid-email': return 'Please enter a valid email address.';
      case 'network-request-failed': return 'Network error. Check your connection.';
      case 'too-many-requests': return 'Too many attempts. Try again later.';
      default: return 'Authentication error. Please try again.';
    }
  }
}
