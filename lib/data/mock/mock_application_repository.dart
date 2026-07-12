import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/mock/mock_database.dart';
import 'package:catalyst/data/repositories/application_repository.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/enums.dart';

class MockApplicationRepository implements ApplicationRepository {
  MockApplicationRepository(this._db);

  final MockDatabase _db;
  static const Duration _latency = Duration(milliseconds: 450);

  @override
  Stream<List<Application>> watchApplicationsByStudent(String studentId) {
    return _db.watch<List<Application>>(() {
      final List<Application> owned = _db.applications
          .where(
            (Application application) => application.studentId == studentId,
          )
          .toList()
        ..sort(
          (Application a, Application b) =>
              b.createdAt.compareTo(a.createdAt),
        );
      return owned;
    });
  }

  @override
  Stream<List<Application>> watchApplicationsByOpportunity(
    String opportunityId,
  ) {
    return _db.watch<List<Application>>(() {
      final List<Application> forOpportunity = _db.applications
          .where(
            (Application application) =>
                application.opportunityId == opportunityId,
          )
          .toList()
        ..sort(
          (Application a, Application b) =>
              b.createdAt.compareTo(a.createdAt),
        );
      return forOpportunity;
    });
  }

  @override
  Stream<List<Application>> watchApplicationsByStartup(String startupId) {
    return _db.watch<List<Application>>(() {
      final List<Application> forStartup = _db.applications
          .where(
            (Application application) => application.startupId == startupId,
          )
          .toList()
        ..sort(
          (Application a, Application b) =>
              b.createdAt.compareTo(a.createdAt),
        );
      return forStartup;
    });
  }

  @override
  Future<bool> hasApplied({
    required String studentId,
    required String opportunityId,
  }) async {
    return _db.applications.any(
      (Application application) =>
          application.studentId == studentId &&
          application.opportunityId == opportunityId,
    );
  }

  @override
  Future<Result<Application>> submitApplication(Application application) async {
    await Future<void>.delayed(_latency);
    final bool duplicate = _db.applications.any(
      (Application existing) =>
          existing.studentId == application.studentId &&
          existing.opportunityId == application.opportunityId,
    );
    if (duplicate) {
      return const Failure<Application>(
        'You have already applied to this opportunity.',
      );
    }
    _db.applications.add(application);
    _db.notifyChanged();
    return Success<Application>(application);
  }

  @override
  Future<Result<Application>> updateStatus({
    required String applicationId,
    required ApplicationStatus status,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final int index = _db.applications.indexWhere(
      (Application existing) => existing.id == applicationId,
    );
    if (index == -1) {
      return const Failure<Application>('Application not found.');
    }
    final Application updated = _db.applications[index].copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    _db.applications[index] = updated;
    _db.notifyChanged();
    return Success<Application>(updated);
  }
}
