import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/student_profile.dart';

abstract interface class StudentProfileRepository {
  Stream<StudentProfile?> watchProfile(String userId);

  Future<StudentProfile?> getProfile(String userId);

  Future<Result<StudentProfile>> upsertProfile(StudentProfile profile);

  Future<Result<StudentProfile>> toggleBookmark({
    required String userId,
    required String opportunityId,
  });
}
