import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/repositories/application_repository.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/enums.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreApplicationRepository implements ApplicationRepository {
  FirestoreApplicationRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _applications =>
      _firestore.collection('applications');

  Stream<List<Application>> _watchWhere(String field, String value) {
    return _applications
        .where(field, isEqualTo: value)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snap) {
          final List<Application> list = snap.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    Application.fromMap(doc.data()),
              )
              .toList()
            ..sort(
              (Application a, Application b) =>
                  b.createdAt.compareTo(a.createdAt),
            );
          return list;
        });
  }

  @override
  Stream<List<Application>> watchApplicationsByStudent(String studentId) {
    return _watchWhere('studentId', studentId);
  }

  @override
  Stream<List<Application>> watchApplicationsByOpportunity(
    String opportunityId,
  ) {
    return _watchWhere('opportunityId', opportunityId);
  }

  @override
  Stream<List<Application>> watchApplicationsByStartup(String startupId) {
    return _watchWhere('startupId', startupId);
  }

  @override
  Future<bool> hasApplied({
    required String studentId,
    required String opportunityId,
  }) async {
    final QuerySnapshot<Map<String, dynamic>> snap = await _applications
        .where('studentId', isEqualTo: studentId)
        .get();
    return snap.docs.any(
      (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
          doc.data()['opportunityId'] == opportunityId,
    );
  }

  @override
  Future<Result<Application>> submitApplication(Application application) async {
    try {
      final bool duplicate = await hasApplied(
        studentId: application.studentId,
        opportunityId: application.opportunityId,
      );
      if (duplicate) {
        return const Failure<Application>(
          'You have already applied to this opportunity.',
        );
      }
      await _applications.doc(application.id).set(application.toMap());
      return Success<Application>(application);
    } on FirebaseException catch (error) {
      return Failure<Application>(
        error.message ?? 'Could not submit application.',
      );
    }
  }

  @override
  Future<Result<Application>> updateStatus({
    required String applicationId,
    required ApplicationStatus status,
  }) async {
    try {
      await _applications.doc(applicationId).update(<String, dynamic>{
        'status': status.name,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      final DocumentSnapshot<Map<String, dynamic>> doc = await _applications
          .doc(applicationId)
          .get();
      final Map<String, dynamic>? data = doc.data();
      if (data == null) {
        return const Failure<Application>('Application not found.');
      }
      return Success<Application>(Application.fromMap(data));
    } on FirebaseException catch (error) {
      return Failure<Application>(error.message ?? 'Could not update status.');
    }
  }
}
