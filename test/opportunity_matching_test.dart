import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/providers/opportunity_providers.dart';
import 'package:flutter_test/flutter_test.dart';

Opportunity buildOpportunity({
  required String id,
  required String title,
  required RoleCategory category,
  required List<String> skills,
  WorkMode workMode = WorkMode.remote,
  bool isPaid = true,
}) {
  final DateTime now = DateTime.now();
  return Opportunity(
    id: id,
    startupId: 'startup_1',
    startupName: 'Kobo Analytics',
    title: title,
    summary: 'summary',
    description: 'description',
    category: category,
    requiredSkills: skills,
    workMode: workMode,
    commitment: CommitmentType.partTime,
    location: 'Kigali',
    isPaid: isPaid,
    stipend: 'stipend',
    positions: 1,
    status: OpportunityStatus.open,
    deadline: now.add(const Duration(days: 10)),
    createdAt: now,
  );
}

void main() {
  group('Opportunity.matchScore', () {
    final Opportunity opportunity = buildOpportunity(
      id: 'opp_1',
      title: 'Flutter Intern',
      category: RoleCategory.software,
      skills: <String>['Flutter', 'Dart', 'Firebase', 'Git'],
    );

    test('returns 100 when the student has every required skill', () {
      expect(
        opportunity.matchScore(<String>['flutter', 'dart', 'firebase', 'git']),
        100,
      );
    });

    test('is case and whitespace insensitive', () {
      expect(
        opportunity.matchScore(<String>['  FLUTTER ', 'DART']),
        50,
      );
    });

    test('returns 0 when there is no overlap', () {
      expect(opportunity.matchScore(<String>['Cooking']), 0);
    });
  });

  group('OpportunityFilter.apply', () {
    final List<Opportunity> source = <Opportunity>[
      buildOpportunity(
        id: 'a',
        title: 'Flutter Engineering Intern',
        category: RoleCategory.software,
        skills: <String>['Flutter'],
        isPaid: true,
      ),
      buildOpportunity(
        id: 'b',
        title: 'Brand Designer',
        category: RoleCategory.design,
        skills: <String>['Figma'],
        workMode: WorkMode.onsite,
        isPaid: false,
      ),
    ];

    test('filters by free text query across title and skills', () {
      const OpportunityFilter filter = OpportunityFilter(query: 'figma');
      final List<Opportunity> result = filter.apply(source);
      expect(result.map((Opportunity o) => o.id), <String>['b']);
    });

    test('filters by category', () {
      const OpportunityFilter filter = OpportunityFilter(
        category: RoleCategory.software,
      );
      expect(filter.apply(source).single.id, 'a');
    });

    test('paid-only hides unpaid roles', () {
      const OpportunityFilter filter = OpportunityFilter(onlyPaid: true);
      expect(filter.apply(source).single.id, 'a');
    });

    test('inactive filter returns everything', () {
      const OpportunityFilter filter = OpportunityFilter();
      expect(filter.apply(source).length, 2);
    });
  });
}
