import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/mock/mock_database.dart';
import 'package:catalyst/data/repositories/startup_repository.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/startup.dart';

class MockStartupRepository implements StartupRepository {
  MockStartupRepository(this._db);

  final MockDatabase _db;
  static const Duration _latency = Duration(milliseconds: 400);

  @override
  Stream<List<Startup>> watchVerifiedStartups() {
    return _db.watch<List<Startup>>(() {
      final List<Startup> verified = _db.startups
          .where((Startup startup) => startup.isVerified)
          .toList()
        ..sort(
          (Startup a, Startup b) => a.name.toLowerCase().compareTo(
            b.name.toLowerCase(),
          ),
        );
      return verified;
    });
  }

  @override
  Stream<Startup?> watchStartupByOwner(String ownerId) {
    return _db.watch<Startup?>(() {
      return _db.startups
          .where((Startup startup) => startup.ownerId == ownerId)
          .firstOrNull;
    });
  }

  @override
  Stream<Startup?> watchStartupById(String startupId) {
    return _db.watch<Startup?>(() {
      return _db.startups
          .where((Startup startup) => startup.id == startupId)
          .firstOrNull;
    });
  }

  @override
  Future<Startup?> getStartupById(String startupId) async {
    return _db.startups
        .where((Startup startup) => startup.id == startupId)
        .firstOrNull;
  }

  @override
  Future<Result<Startup>> registerStartup(Startup startup) async {
    await Future<void>.delayed(_latency);
    final bool ownerHasStartup = _db.startups.any(
      (Startup existing) => existing.ownerId == startup.ownerId,
    );
    if (ownerHasStartup) {
      return const Failure<Startup>(
        'You already registered a startup on Catalyst.',
      );
    }
    _db.startups.add(startup);
    _db.notifyChanged();
    return Success<Startup>(startup);
  }

  @override
  Future<Result<Startup>> updateStartup(Startup startup) async {
    await Future<void>.delayed(_latency);
    final int index = _db.startups.indexWhere(
      (Startup existing) => existing.id == startup.id,
    );
    if (index == -1) {
      return const Failure<Startup>('Startup not found.');
    }
    _db.startups[index] = startup;
    _db.notifyChanged();
    return Success<Startup>(startup);
  }

  @override
  Future<Result<Startup>> setVerificationStatus({
    required String startupId,
    required VerificationStatus status,
  }) async {
    await Future<void>.delayed(_latency);
    final int index = _db.startups.indexWhere(
      (Startup existing) => existing.id == startupId,
    );
    if (index == -1) {
      return const Failure<Startup>('Startup not found.');
    }
    final Startup updated = _db.startups[index].copyWith(
      verificationStatus: status,
    );
    _db.startups[index] = updated;
    _db.notifyChanged();
    return Success<Startup>(updated);
  }
}
