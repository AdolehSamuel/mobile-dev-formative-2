import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/repositories/student_profile_repository.dart';
import 'package:catalyst/models/student_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreStudentProfileRepository implements StudentProfileRepository {
  FirestoreStudentProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection('studentProfiles');

  @override
  Stream<StudentProfile?> watchProfile(String userId) {
    return _profiles.doc(userId).snapshots().map((
      DocumentSnapshot<Map<String, dynamic>> doc,
    ) {
      final Map<String, dynamic>? data = doc.data();
      return data == null ? null : StudentProfile.fromMap(data);
    });
  }

  @override
  Future<StudentProfile?> getProfile(String userId) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _profiles
        .doc(userId)
        .get();
    final Map<String, dynamic>? data = doc.data();
    return data == null ? null : StudentProfile.fromMap(data);
  }

  @override
  Future<Result<StudentProfile>> upsertProfile(StudentProfile profile) async {
    try {
      await _profiles.doc(profile.userId).set(profile.toMap());
      return Success<StudentProfile>(profile);
    } on FirebaseException catch (error) {
      return Failure<StudentProfile>(
        error.message ?? 'Could not save profile.',
      );
    }
  }

  @override
  Future<Result<StudentProfile>> toggleBookmark({
    required String userId,
    required String opportunityId,
  }) async {
    try {
      final StudentProfile? profile = await getProfile(userId);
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
      await _profiles.doc(userId).update(<String, dynamic>{
        'bookmarkedOpportunityIds': bookmarks,
      });
      return Success<StudentProfile>(
        profile.copyWith(bookmarkedOpportunityIds: bookmarks),
      );
    } on FirebaseException catch (error) {
      return Failure<StudentProfile>(
        error.message ?? 'Could not update bookmark.',
      );
    }
  }
}
