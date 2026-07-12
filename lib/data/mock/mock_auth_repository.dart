import 'dart:async';

import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/mock/mock_database.dart';
import 'package:catalyst/data/repositories/auth_repository.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/student_profile.dart';
import 'package:uuid/uuid.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._db);

  final MockDatabase _db;
  final StreamController<AppUser?> _authState =
      StreamController<AppUser?>.broadcast();
  final Uuid _uuid = const Uuid();

  AppUser? _current;

  static const Duration _latency = Duration(milliseconds: 550);

  @override
  AppUser? get currentUser => _current;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _authState.stream;
  }

  @override
  Future<Result<AppUser>> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    await Future<void>.delayed(_latency);
    final String normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.endsWith('@alustudent.com')) {
      return const Failure<AppUser>(
        'Please use your ALU student email (@alustudent.com).',
      );
    }
    final bool exists = _db.users.any(
      (AppUser user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (exists) {
      return const Failure<AppUser>('An account with this email exists.');
    }
    final AppUser user = AppUser(
      id: _uuid.v4(),
      name: name.trim(),
      email: normalizedEmail,
      role: role,
      createdAt: DateTime.now(),
    );
    _db.users.add(user);
    _db.passwords[normalizedEmail] = password;
    if (role == UserRole.student) {
      _db.studentProfiles[user.id] = StudentProfile(
        userId: user.id,
        program: '',
        graduationYear: DateTime.now().year + 2,
        bio: '',
        skills: <String>[],
        portfolioUrl: '',
        bookmarkedOpportunityIds: <String>[],
      );
    }
    _db.notifyChanged();
    _current = user;
    _authState.add(user);
    return Success<AppUser>(user);
  }

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    final String normalizedEmail = email.trim().toLowerCase();
    final AppUser? match = _db.users
        .where((AppUser user) => user.email.toLowerCase() == normalizedEmail)
        .firstOrNull;
    if (match == null || _db.passwords[normalizedEmail] != password) {
      return const Failure<AppUser>('Invalid email or password.');
    }
    _current = match;
    _authState.add(match);
    return Success<AppUser>(match);
  }

  @override
  Future<Result<void>> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _current = null;
    _authState.add(null);
    return const Success<void>(null);
  }

  @override
  Future<Result<AppUser>> updateProfile({
    required String name,
    String? headline,
    String? photoUrl,
  }) async {
    await Future<void>.delayed(_latency);
    final AppUser? existing = _current;
    if (existing == null) {
      return const Failure<AppUser>('You are not signed in.');
    }
    final AppUser updated = existing.copyWith(
      name: name.trim(),
      headline: headline,
      photoUrl: photoUrl,
    );
    final int index = _db.users.indexWhere(
      (AppUser user) => user.id == existing.id,
    );
    if (index != -1) {
      _db.users[index] = updated;
    }
    _current = updated;
    _db.notifyChanged();
    _authState.add(updated);
    return Success<AppUser>(updated);
  }
}
