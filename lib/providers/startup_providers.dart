import 'dart:async';

import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:catalyst/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

final StreamProvider<List<Startup>> verifiedStartupsProvider =
    StreamProvider<List<Startup>>((Ref ref) {
      return ref.watch(startupRepositoryProvider).watchVerifiedStartups();
    });

final StreamProvider<Startup?> myStartupProvider = StreamProvider<Startup?>((
  Ref ref,
) {
  final String? userId = ref.watch(currentUserProvider)?.id;
  if (userId == null) {
    return Stream<Startup?>.value(null);
  }
  return ref.watch(startupRepositoryProvider).watchStartupByOwner(userId);
});

final StreamProviderFamily<Startup?, String> startupByIdProvider =
    StreamProvider.family<Startup?, String>((Ref ref, String startupId) {
      return ref.watch(startupRepositoryProvider).watchStartupById(startupId);
    });

class StartupController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> register(Startup startup) async {
    return _run(
      () => ref.read(startupRepositoryProvider).registerStartup(startup),
    );
  }

  Future<bool> saveStartup(Startup startup) async {
    return _run(
      () => ref.read(startupRepositoryProvider).updateStartup(startup),
    );
  }

  Future<bool> setVerification({
    required String startupId,
    required VerificationStatus status,
  }) async {
    return _run(
      () => ref.read(startupRepositoryProvider).setVerificationStatus(
        startupId: startupId,
        status: status,
      ),
    );
  }

  Future<bool> _run(Future<Result<Startup>> Function() action) async {
    state = const AsyncLoading<void>();
    final Result<Startup> result = await action();
    return result.when(
      success: (Startup _) {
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

final AsyncNotifierProvider<StartupController, void> startupControllerProvider =
    AsyncNotifierProvider<StartupController, void>(StartupController.new);
