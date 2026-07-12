import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/startup.dart';

abstract interface class StartupRepository {
  Stream<List<Startup>> watchVerifiedStartups();

  Stream<Startup?> watchStartupByOwner(String ownerId);

  Stream<Startup?> watchStartupById(String startupId);

  Future<Startup?> getStartupById(String startupId);

  Future<Result<Startup>> registerStartup(Startup startup);

  Future<Result<Startup>> updateStartup(Startup startup);

  Future<Result<Startup>> setVerificationStatus({
    required String startupId,
    required VerificationStatus status,
  });
}
