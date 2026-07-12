import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/opportunity.dart';

abstract interface class OpportunityRepository {
  Stream<List<Opportunity>> watchOpenOpportunities();

  Stream<List<Opportunity>> watchOpportunitiesByStartup(String startupId);

  Stream<Opportunity?> watchOpportunityById(String opportunityId);

  Future<Opportunity?> getOpportunityById(String opportunityId);

  Future<Result<Opportunity>> createOpportunity(Opportunity opportunity);

  Future<Result<Opportunity>> updateOpportunity(Opportunity opportunity);

  Future<Result<void>> deleteOpportunity(String opportunityId);
}
