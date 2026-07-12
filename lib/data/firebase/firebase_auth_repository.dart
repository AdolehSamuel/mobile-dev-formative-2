import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/repositories/auth_repository.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/student_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AppUser? _cachedUser;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  AppUser? get currentUser => _cachedUser;

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((User? user) async {
      if (user == null) {
        _cachedUser = null;
        return null;
      }
      final AppUser appUser = await _resolveUser(user);
      _cachedUser = appUser;
      return appUser;
    });
  }

  Future<AppUser> _resolveUser(User user) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _users
        .doc(user.uid)
        .get();
    final Map<String, dynamic>? data = doc.data();
    if (data != null) {
      return AppUser.fromMap(data);
    }
    return AppUser(
      id: user.uid,
      name: user.displayName ?? user.email ?? 'Member',
      email: user.email ?? '',
      role: UserRole.student,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<Result<AppUser>> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.endsWith('@alustudent.com')) {
      return const Failure<AppUser>(
        'Please use your ALU student email (@alustudent.com).',
      );
    }
    try {
      final UserCredential credential = await _auth
          .createUserWithEmailAndPassword(
            email: normalizedEmail,
            password: password,
          );
      final User user = credential.user!;
      await user.updateDisplayName(name.trim());
      final AppUser appUser = AppUser(
        id: user.uid,
        name: name.trim(),
        email: normalizedEmail,
        role: role,
        createdAt: DateTime.now(),
      );
      await _users.doc(user.uid).set(appUser.toMap());
      if (role == UserRole.student) {
        final StudentProfile profile = StudentProfile(
          userId: user.uid,
          program: '',
          graduationYear: DateTime.now().year + 2,
          bio: '',
          skills: <String>[],
          portfolioUrl: '',
          bookmarkedOpportunityIds: <String>[],
        );
        await _firestore
            .collection('studentProfiles')
            .doc(user.uid)
            .set(profile.toMap());
      }
      _cachedUser = appUser;
      return Success<AppUser>(appUser);
    } on FirebaseAuthException catch (error) {
      return Failure<AppUser>(_authMessage(error));
    }
  }

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth
          .signInWithEmailAndPassword(
            email: email.trim().toLowerCase(),
            password: password,
          );
      final AppUser appUser = await _resolveUser(credential.user!);
      _cachedUser = appUser;
      return Success<AppUser>(appUser);
    } on FirebaseAuthException catch (error) {
      return Failure<AppUser>(_authMessage(error));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    await _auth.signOut();
    _cachedUser = null;
    return const Success<void>(null);
  }

  @override
  Future<Result<AppUser>> updateProfile({
    required String name,
    String? headline,
    String? photoUrl,
  }) async {
    final User? user = _auth.currentUser;
    final AppUser? existing = _cachedUser;
    if (user == null || existing == null) {
      return const Failure<AppUser>('You are not signed in.');
    }
    final AppUser updated = existing.copyWith(
      name: name.trim(),
      headline: headline,
      photoUrl: photoUrl,
    );
    await _users.doc(user.uid).set(updated.toMap());
    await user.updateDisplayName(name.trim());
    _cachedUser = updated;
    return Success<AppUser>(updated);
  }

  String _authMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'weak-password':
        return 'Please choose a stronger password.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }
}
