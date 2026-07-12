import 'dart:async';

import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:catalyst/providers/repository_providers.dart';
import 'package:catalyst/providers/startup_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

final StreamProvider<List<Application>> myApplicationsProvider =
    StreamProvider<List<Application>>((Ref ref) {
      final String? studentId = ref.watch(currentUserProvider)?.id;
      if (studentId == null) {
        return Stream<List<Application>>.value(<Application>[]);
      }
      return ref
          .watch(applicationRepositoryProvider)
          .watchApplicationsByStudent(studentId);
    });

final StreamProvider<List<Application>> startupApplicationsProvider =
    StreamProvider<List<Application>>((Ref ref) {
      final Startup? startup = ref.watch(myStartupProvider).value;
      if (startup == null) {
        return Stream<List<Application>>.value(<Application>[]);
      }
      return ref
          .watch(applicationRepositoryProvider)
          .watchApplicationsByStartup(startup.id);
    });

final StreamProviderFamily<List<Application>, String>
applicationsByOpportunityProvider =
    StreamProvider.family<List<Application>, String>((
      Ref ref,
      String opportunityId,
    ) {
      return ref
          .watch(applicationRepositoryProvider)
          .watchApplicationsByOpportunity(opportunityId);
    });

final FutureProviderFamily<bool, String> hasAppliedProvider =
    FutureProvider.family<bool, String>((Ref ref, String opportunityId) async {
      final String? studentId = ref.watch(currentUserProvider)?.id;
      if (studentId == null) {
        return false;
      }
      ref.watch(myApplicationsProvider);
      return ref.watch(applicationRepositoryProvider).hasApplied(
        studentId: studentId,
        opportunityId: opportunityId,
      );
    });

class ApplicationController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> submit(Application application) async {
    return _run(
      () => ref.read(applicationRepositoryProvider).submitApplication(
        application,
      ),
    );
  }

  Future<bool> setStatus({
    required String applicationId,
    required ApplicationStatus status,
  }) async {
    return _run(
      () => ref.read(applicationRepositoryProvider).updateStatus(
        applicationId: applicationId,
        status: status,
      ),
    );
  }

  Future<bool> _run(Future<Result<Application>> Function() action) async {
    state = const AsyncLoading<void>();
    final Result<Application> result = await action();
    return result.when(
      success: (Application _) {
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

final AsyncNotifierProvider<ApplicationController, void>
applicationControllerProvider =
    AsyncNotifierProvider<ApplicationController, void>(
      ApplicationController.new,
    );
