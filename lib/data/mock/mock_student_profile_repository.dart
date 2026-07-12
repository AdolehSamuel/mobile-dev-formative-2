import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/mock/mock_database.dart';
import 'package:catalyst/data/repositories/student_profile_repository.dart';
import 'package:catalyst/models/student_profile.dart';

class MockStudentProfileRepository implements StudentProfileRepository {
  MockStudentProfileRepository(this._db);

  final MockDatabase _db;
  static const Duration _latency = Duration(milliseconds: 350);

  @override
  Stream<StudentProfile?> watchProfile(String userId) {
    return _db.watch<StudentProfile?>(() => _db.studentProfiles[userId]);
  }

  @override
  Future<StudentProfile?> getProfile(String userId) async {
    return _db.studentProfiles[userId];
  }

  @override
  Future<Result<StudentProfile>> upsertProfile(StudentProfile profile) async {
    await Future<void>.delayed(_latency);
    _db.studentProfiles[profile.userId] = profile;
    _db.notifyChanged();
    return Success<StudentProfile>(profile);
  }

  @override
  Future<Result<StudentProfile>> toggleBookmark({
    required String userId,
    required String opportunityId,
  }) async {
    final StudentProfile? profile = _db.studentProfiles[userId];
    if (profile == null) {
      return const Failure<StudentProfile>('Profile not found.');
    }
    final List<String> bookmarks = List<String>.from(
      profile.bookmarkedOpportunityIds,
    );
    if (bookmarks.contains(opportunityId)) {
      bookmarks.remove(opportunityId);
    } else {
      bookmarks.add(opportunityId);
    }
    final StudentProfile updated = profile.copyWith(
      bookmarkedOpportunityIds: bookmarks,
    );
    _db.studentProfiles[userId] = updated;
    _db.notifyChanged();
    return Success<StudentProfile>(updated);
  }
}
