import 'dart:async';

import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/repository_providers.dart';
import 'package:catalyst/providers/startup_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

class OpportunityFilter {
  const OpportunityFilter({
    this.query = '',
    this.category,
    this.workMode,
    this.onlyPaid = false,
  });

  final String query;
  final RoleCategory? category;
  final WorkMode? workMode;
  final bool onlyPaid;

  bool get isActive =>
      query.isNotEmpty ||
      category != null ||
      workMode != null ||
      onlyPaid;

  OpportunityFilter copyWith({
    String? query,
    RoleCategory? category,
    WorkMode? workMode,
    bool? onlyPaid,
    bool clearCategory = false,
    bool clearWorkMode = false,
  }) {
    return OpportunityFilter(
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      workMode: clearWorkMode ? null : (workMode ?? this.workMode),
      onlyPaid: onlyPaid ?? this.onlyPaid,
    );
  }

  List<Opportunity> apply(List<Opportunity> source) {
    final String normalizedQuery = query.trim().toLowerCase();
    return source.where((Opportunity opportunity) {
      final bool matchesQuery =
          normalizedQuery.isEmpty ||
          opportunity.title.toLowerCase().contains(normalizedQuery) ||
          opportunity.startupName.toLowerCase().contains(normalizedQuery) ||
          opportunity.summary.toLowerCase().contains(normalizedQuery) ||
          opportunity.requiredSkills.any(
            (String skill) => skill.toLowerCase().contains(normalizedQuery),
          );
      final bool matchesCategory =
          category == null || opportunity.category == category;
      final bool matchesWorkMode =
          workMode == null || opportunity.workMode == workMode;
      final bool matchesPaid = !onlyPaid || opportunity.isPaid;
      return matchesQuery &&
          matchesCategory &&
          matchesWorkMode &&
          matchesPaid;
    }).toList();
  }
}

class OpportunityFilterController extends Notifier<OpportunityFilter> {
  @override
  OpportunityFilter build() => const OpportunityFilter();

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void setCategory(RoleCategory? category) {
    state = category == null
        ? state.copyWith(clearCategory: true)
        : state.copyWith(category: category);
  }

  void setWorkMode(WorkMode? workMode) {
    state = workMode == null
        ? state.copyWith(clearWorkMode: true)
        : state.copyWith(workMode: workMode);
  }

  void setOnlyPaid(bool onlyPaid) {
    state = state.copyWith(onlyPaid: onlyPaid);
  }

  void reset() {
    state = const OpportunityFilter();
  }
}

final NotifierProvider<OpportunityFilterController, OpportunityFilter>
opportunityFilterProvider =
    NotifierProvider<OpportunityFilterController, OpportunityFilter>(
      OpportunityFilterController.new,
    );

final StreamProvider<List<Opportunity>> openOpportunitiesProvider =
    StreamProvider<List<Opportunity>>((Ref ref) {
      return ref.watch(opportunityRepositoryProvider).watchOpenOpportunities();
    });

final Provider<AsyncValue<List<Opportunity>>> filteredOpportunitiesProvider =
    Provider<AsyncValue<List<Opportunity>>>((Ref ref) {
      final AsyncValue<List<Opportunity>> source = ref.watch(
        openOpportunitiesProvider,
      );
      final OpportunityFilter filter = ref.watch(opportunityFilterProvider);
      return source.whenData(
        (List<Opportunity> list) => filter.apply(list),
      );
    });

final StreamProvider<List<Opportunity>> myOpportunitiesProvider =
    StreamProvider<List<Opportunity>>((Ref ref) {
      final Startup? startup = ref.watch(myStartupProvider).value;
      if (startup == null) {
        return Stream<List<Opportunity>>.value(<Opportunity>[]);
      }
      return ref
          .watch(opportunityRepositoryProvider)
          .watchOpportunitiesByStartup(startup.id);
    });

final StreamProviderFamily<List<Opportunity>, String>
opportunitiesByStartupProvider =
    StreamProvider.family<List<Opportunity>, String>((
      Ref ref,
      String startupId,
    ) {
      return ref
          .watch(opportunityRepositoryProvider)
          .watchOpportunitiesByStartup(startupId);
    });

final StreamProviderFamily<Opportunity?, String> opportunityByIdProvider =
    StreamProvider.family<Opportunity?, String>((
      Ref ref,
      String opportunityId,
    ) {
      return ref
          .watch(opportunityRepositoryProvider)
          .watchOpportunityById(opportunityId);
    });

class OpportunityController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> create(Opportunity opportunity) async {
    return _run(
      () => ref.read(opportunityRepositoryProvider).createOpportunity(
        opportunity,
      ),
    );
  }

  Future<bool> saveOpportunity(Opportunity opportunity) async {
    return _run(
      () => ref.read(opportunityRepositoryProvider).updateOpportunity(
        opportunity,
      ),
    );
  }

  Future<bool> setStatus({
    required Opportunity opportunity,
    required OpportunityStatus status,
  }) async {
    return _run(
      () => ref.read(opportunityRepositoryProvider).updateOpportunity(
        opportunity.copyWith(status: status),
      ),
    );
  }

  Future<bool> _run(Future<Result<Opportunity>> Function() action) async {
    state = const AsyncLoading<void>();
    final Result<Opportunity> result = await action();
    return result.when(
      success: (Opportunity _) {
        state = const AsyncData<void>(null);
        return true;
      },
      failure: (String message) {
        state = AsyncError<void>(message, StackTrace.current);
        return false;
      },
    );
  }
}

final AsyncNotifierProvider<OpportunityController, void>
opportunityControllerProvider =
    AsyncNotifierProvider<OpportunityController, void>(
      OpportunityController.new,
    );
