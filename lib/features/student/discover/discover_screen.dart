import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/widgets/app_avatar.dart';
import 'package:catalyst/core/widgets/async_value_view.dart';
import 'package:catalyst/core/widgets/empty_state.dart';
import 'package:catalyst/features/student/discover/widgets/filter_sheet.dart';
import 'package:catalyst/features/student/discover/widgets/opportunity_card.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:catalyst/providers/opportunity_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppUser? user = ref.watch(currentUserProvider);
    final OpportunityFilter filter = ref.watch(opportunityFilterProvider);
    final AsyncValue<List<Opportunity>> opportunities = ref.watch(
      filteredOpportunitiesProvider,
    );
    final TextTheme text = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Hi ${user?.name.split(' ').first ?? 'there'} 👋',
                        style: text.bodyMedium,
                      ),
                      const SizedBox(height: 2),
                      Text('Find your next role', style: text.headlineSmall),
                    ],
                  ),
                ),
                AppAvatar(label: user?.initials ?? '?', size: 46),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (String value) => ref
                        .read(opportunityFilterProvider.notifier)
                        .setQuery(value),
                    decoration: InputDecoration(
                      hintText: 'Search roles, startups, skills',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.inkFaint,
                      ),
                      suffixIcon: filter.query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(opportunityFilterProvider.notifier)
                                    .setQuery('');
                              },
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _FilterButton(
                  active: filter.workMode != null || filter.onlyPaid,
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (BuildContext context) => const FilterSheet(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: <Widget>[
                _CategoryChip(
                  label: 'All',
                  selected: filter.category == null,
                  onTap: () => ref
                      .read(opportunityFilterProvider.notifier)
                      .setCategory(null),
                ),
                ...RoleCategory.values.map(
                  (RoleCategory category) => _CategoryChip(
                    label: category.label,
                    selected: filter.category == category,
                    onTap: () => ref
                        .read(opportunityFilterProvider.notifier)
                        .setCategory(category),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: AsyncValueView<List<Opportunity>>(
              value: opportunities,
              data: (List<Opportunity> list) {
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No opportunities found',
                    message: filter.isActive
                        ? 'Try clearing your filters or search terms.'
                        : 'New roles will appear here as startups post them.',
                    action: filter.isActive
                        ? OutlinedButton(
                            onPressed: () {
                              _searchController.clear();
                              ref
                                  .read(opportunityFilterProvider.notifier)
                                  .reset();
                            },
                            child: const Text('Clear filters'),
                          )
                        : null,
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: list.length,
                  separatorBuilder: (BuildContext _, int _) =>
                      const SizedBox(height: 14),
                  itemBuilder: (BuildContext context, int index) =>
                      OpportunityCard(opportunity: list[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        width: 52,
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Icon(
          Icons.tune_rounded,
          color: active ? Colors.white : AppColors.inkMuted,
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppColors.ink : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}
