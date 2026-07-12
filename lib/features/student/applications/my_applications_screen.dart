import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/formatters.dart';
import 'package:catalyst/core/widgets/app_avatar.dart';
import 'package:catalyst/core/widgets/async_value_view.dart';
import 'package:catalyst/core/widgets/empty_state.dart';
import 'package:catalyst/core/widgets/status_pill.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/providers/application_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Application>> applications = ref.watch(
      myApplicationsProvider,
    );
    final TextTheme text = Theme.of(context).textTheme;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text('My applications', style: text.headlineSmall),
          ),
          Expanded(
            child: AsyncValueView<List<Application>>(
              value: applications,
              data: (List<Application> list) {
                if (list.isEmpty) {
                  return const EmptyState(
                    icon: Icons.description_outlined,
                    title: 'No applications yet',
                    message:
                        'When you apply to a role, you can track its status '
                        'here in real time.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: list.length,
                  separatorBuilder: (BuildContext _, int _) =>
                      const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) =>
                      _ApplicationCard(application: list[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationCard extends ConsumerWidget {
  const _ApplicationCard({required this.application});

  final Application application;

  Future<void> _withdraw(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Withdraw application?'),
        content: const Text(
          'This will remove your application from the startup pipeline.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(applicationControllerProvider.notifier).setStatus(
        applicationId: application.id,
        status: ApplicationStatus.withdrawn,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AppAvatar(
                label: application.startupName.substring(0, 1),
                square: true,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      application.opportunityTitle,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(application.startupName, style: text.bodySmall),
                  ],
                ),
              ),
              ApplicationStatusPill(status: application.status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              const Icon(
                Icons.update_rounded,
                size: 15,
                color: AppColors.inkFaint,
              ),
              const SizedBox(width: 5),
              Text(
                'Updated ${Formatters.relativeDate(application.updatedAt)}',
                style: text.bodySmall,
              ),
              const Spacer(),
              if (!application.status.isTerminal)
                TextButton(
                  onPressed: () => _withdraw(context, ref),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Withdraw'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
