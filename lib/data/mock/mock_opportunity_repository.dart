import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/mock/mock_database.dart';
import 'package:catalyst/data/repositories/opportunity_repository.dart';
import 'package:catalyst/models/opportunity.dart';

class MockOpportunityRepository implements OpportunityRepository {
  MockOpportunityRepository(this._db);

  final MockDatabase _db;
  static const Duration _latency = Duration(milliseconds: 400);

  @override
  Stream<List<Opportunity>> watchOpenOpportunities() {
    return _db.watch<List<Opportunity>>(() {
      final List<Opportunity> open = _db.opportunities
          .where((Opportunity opportunity) => opportunity.isOpen)
          .toList()
        ..sort(
          (Opportunity a, Opportunity b) =>
              b.createdAt.compareTo(a.createdAt),
        );
      return open;
    });
  }

  @override
  Stream<List<Opportunity>> watchOpportunitiesByStartup(String startupId) {
    return _db.watch<List<Opportunity>>(() {
      final List<Opportunity> owned = _db.opportunities
          .where((Opportunity opportunity) => opportunity.startupId == startupId)
          .toList()
        ..sort(
          (Opportunity a, Opportunity b) =>
              b.createdAt.compareTo(a.createdAt),
        );
      return owned;
    });
  }

  @override
  Stream<Opportunity?> watchOpportunityById(String opportunityId) {
    return _db.watch<Opportunity?>(() {
      return _db.opportunities
          .where((Opportunity opportunity) => opportunity.id == opportunityId)
          .firstOrNull;
    });
  }

  @override
  Future<Opportunity?> getOpportunityById(String opportunityId) async {
    return _db.opportunities
        .where((Opportunity opportunity) => opportunity.id == opportunityId)
        .firstOrNull;
  }

  @override
  Future<Result<Opportunity>> createOpportunity(Opportunity opportunity) async {
    await Future<void>.delayed(_latency);
    _db.opportunities.add(opportunity);
    _db.notifyChanged();
    return Success<Opportunity>(opportunity);
  }

  @override
  Future<Result<Opportunity>> updateOpportunity(Opportunity opportunity) async {
    await Future<void>.delayed(_latency);
    final int index = _db.opportunities.indexWhere(
      (Opportunity existing) => existing.id == opportunity.id,
    );
    if (index == -1) {
      return const Failure<Opportunity>('Opportunity not found.');
    }
    _db.opportunities[index] = opportunity;
    _db.notifyChanged();
    return Success<Opportunity>(opportunity);
  }

  @override
  Future<Result<void>> deleteOpportunity(String opportunityId) async {
    await Future<void>.delayed(_latency);
    _db.opportunities.removeWhere(
      (Opportunity opportunity) => opportunity.id == opportunityId,
    );
    _db.notifyChanged();
    return const Success<void>(null);
  }
}
