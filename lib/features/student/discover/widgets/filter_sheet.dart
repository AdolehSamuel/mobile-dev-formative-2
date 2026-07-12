import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/providers/opportunity_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FilterSheet extends ConsumerWidget {
  const FilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OpportunityFilter filter = ref.watch(opportunityFilterProvider);
    final OpportunityFilterController controller = ref.read(
      opportunityFilterProvider.notifier,
    );
    final TextTheme text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Filters', style: text.titleLarge),
          const SizedBox(height: 20),
          Text('Work mode', style: text.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: <Widget>[
              _Choice(
                label: 'Any',
                selected: filter.workMode == null,
                onTap: () => controller.setWorkMode(null),
              ),
              ...WorkMode.values.map(
                (WorkMode mode) => _Choice(
                  label: mode.label,
                  selected: filter.workMode == mode,
                  onTap: () => controller.setWorkMode(mode),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Paid only', style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'Hide unpaid opportunities',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: filter.onlyPaid,
                activeThumbColor: AppColors.primary,
                onChanged: controller.setOnlyPaid,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    controller.reset();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Show results'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primary : AppColors.inkMuted,
          ),
        ),
      ),
    );
  }
}
