import 'dart:async';

import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/student_profile.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:catalyst/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final StreamProvider<StudentProfile?> myProfileProvider =
    StreamProvider<StudentProfile?>((Ref ref) {
      final String? userId = ref.watch(currentUserProvider)?.id;
      if (userId == null) {
        return Stream<StudentProfile?>.value(null);
      }
      return ref.watch(studentProfileRepositoryProvider).watchProfile(userId);
    });

class ProfileController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> save(StudentProfile profile) async {
    state = const AsyncLoading<void>();
    final Result<StudentProfile> result = await ref
        .read(studentProfileRepositoryProvider)
        .upsertProfile(profile);
    return result.when(
      success: (StudentProfile _) {
        state = const AsyncData<void>(null);
        return true;
      },
      failure: (String message) {
        state = AsyncError<void>(message, StackTrace.current);
        return false;
      },
    );
  }

  Future<void> toggleBookmark(String opportunityId) async {
    final String? userId = ref.read(currentUserProvider)?.id;
    if (userId == null) {
      return;
    }
    await ref.read(studentProfileRepositoryProvider).toggleBookmark(
      userId: userId,
      opportunityId: opportunityId,
    );
  }
}

final AsyncNotifierProvider<ProfileController, void> profileControllerProvider =
    AsyncNotifierProvider<ProfileController, void>(ProfileController.new);
