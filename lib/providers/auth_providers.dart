import 'dart:async';

import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final StreamProvider<AppUser?> authStateProvider = StreamProvider<AppUser?>((
  Ref ref,
) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

final Provider<AppUser?> currentUserProvider = Provider<AppUser?>((Ref ref) {
  return ref.watch(authStateProvider).value;
});

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _run(
      () => ref.read(authRepositoryProvider).signIn(
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    return _run(
      () => ref.read(authRepositoryProvider).signUp(
        name: name,
        email: email,
        password: password,
        role: role,
      ),
    );
  }

  Future<void> signOut() async {
    state = const AsyncLoading<void>();
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData<void>(null);
  }

  Future<bool> _run(Future<Result<AppUser>> Function() action) async {
    state = const AsyncLoading<void>();
    final Result<AppUser> result = await action();
    return result.when(
      success: (AppUser _) {
        state = const AsyncData<void>(null);
        return true;
      },
      failure: (String message) {
        state = AsyncError<void>(message, StackTrace.current);
        return false;
      },
    );
  }
}

final AsyncNotifierProvider<AuthController, void> authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
