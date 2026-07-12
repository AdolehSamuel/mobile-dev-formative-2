import 'package:catalyst/core/router/app_routes.dart';
import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/formatters.dart';
import 'package:catalyst/core/widgets/app_avatar.dart';
import 'package:catalyst/core/widgets/async_value_view.dart';
import 'package:catalyst/core/widgets/empty_state.dart';
import 'package:catalyst/core/widgets/status_pill.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/application_providers.dart';
import 'package:catalyst/providers/startup_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class StartupInboxScreen extends ConsumerWidget {
  const StartupInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Startup? startup = ref.watch(myStartupProvider).value;
    final TextTheme text = Theme.of(context).textTheme;

    if (startup == null) {
      return const SafeArea(
        child: EmptyState(
          icon: Icons.inbox_rounded,
          title: 'No applicants yet',
          message: 'Register your startup and post a role to receive applicants.',
        ),
      );
    }

    final AsyncValue<List<Application>> applications = ref.watch(
      startupApplicationsProvider,
    );

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text('Applicants', style: text.headlineSmall),
          ),
          Expanded(
            child: AsyncValueView<List<Application>>(
              value: applications,
              data: (List<Application> list) {
                if (list.isEmpty) {
                  return const EmptyState(
                    icon: Icons.inbox_rounded,
                    title: 'No applicants yet',
                    message:
                        'Applicants across all your roles will show up here.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: list.length,
                  separatorBuilder: (BuildContext _, int _) =>
                      const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int index) =>
                      _InboxTile(application: list[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InboxTile extends StatelessWidget {
  const _InboxTile({required this.application});

  final Application application;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(
          AppRoutes.applicantsPath(application.opportunityId),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              AppAvatar(label: _initials(application.studentName), size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(application.studentName, style: text.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      application.opportunityTitle,
                      style: text.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        ApplicationStatusPill(status: application.status),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.relativeDate(application.createdAt),
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.inkFaint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String name) {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
          .toUpperCase();
    }
    return name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  }
}
