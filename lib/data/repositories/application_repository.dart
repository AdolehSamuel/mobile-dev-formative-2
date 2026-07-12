import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/enums.dart';

abstract interface class ApplicationRepository {
  Stream<List<Application>> watchApplicationsByStudent(String studentId);

  Stream<List<Application>> watchApplicationsByOpportunity(String opportunityId);

  Stream<List<Application>> watchApplicationsByStartup(String startupId);

  Future<bool> hasApplied({
    required String studentId,
    required String opportunityId,
  });

  Future<Result<Application>> submitApplication(Application application);

  Future<Result<Application>> updateStatus({
    required String applicationId,
    required ApplicationStatus status,
  });
}
