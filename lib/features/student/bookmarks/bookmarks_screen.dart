import 'package:catalyst/core/widgets/async_value_view.dart';
import 'package:catalyst/core/widgets/empty_state.dart';
import 'package:catalyst/features/student/discover/widgets/opportunity_card.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/models/student_profile.dart';
import 'package:catalyst/providers/opportunity_providers.dart';
import 'package:catalyst/providers/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StudentProfile? profile = ref.watch(myProfileProvider).value;
    final AsyncValue<List<Opportunity>> opportunities = ref.watch(
      openOpportunitiesProvider,
    );
    final TextTheme text = Theme.of(context).textTheme;
    final Set<String> saved = (profile?.bookmarkedOpportunityIds ?? <String>[])
        .toSet();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text('Saved', style: text.headlineSmall),
          ),
          Expanded(
            child: AsyncValueView<List<Opportunity>>(
              value: opportunities,
              data: (List<Opportunity> list) {
                final List<Opportunity> savedList = list
                    .where((Opportunity o) => saved.contains(o.id))
                    .toList();
                if (savedList.isEmpty) {
                  return const EmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: 'Nothing saved yet',
                    message:
                        'Tap the bookmark icon on any opportunity to keep it '
                        'here for later.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: savedList.length,
                  separatorBuilder: (BuildContext _, int _) =>
                      const SizedBox(height: 14),
                  itemBuilder: (BuildContext context, int index) =>
                      OpportunityCard(opportunity: savedList[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
