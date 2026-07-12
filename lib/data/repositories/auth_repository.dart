import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/models/enums.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<Result<AppUser>> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  });

  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  });

  Future<Result<void>> signOut();

  Future<Result<AppUser>> updateProfile({
    required String name,
    String? headline,
    String? photoUrl,
  });
}
