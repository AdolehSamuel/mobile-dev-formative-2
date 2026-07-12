import 'package:catalyst/core/router/app_routes.dart';
import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/formatters.dart';
import 'package:catalyst/core/widgets/app_avatar.dart';
import 'package:catalyst/core/widgets/async_value_view.dart';
import 'package:catalyst/core/widgets/empty_state.dart';
import 'package:catalyst/core/widgets/pill.dart';
import 'package:catalyst/core/widgets/status_pill.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/application_providers.dart';
import 'package:catalyst/providers/opportunity_providers.dart';
import 'package:catalyst/providers/startup_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class StartupDashboardScreen extends ConsumerWidget {
  const StartupDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Startup?> startup = ref.watch(myStartupProvider);

    return SafeArea(
      child: AsyncValueView<Startup?>(
        value: startup,
        data: (Startup? value) {
          if (value == null) {
            return const _RegisterPrompt();
          }
          return _Dashboard(startup: value);
        },
      ),
    );
  }
}

class _RegisterPrompt extends StatelessWidget {
  const _RegisterPrompt();

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.rocket_launch_rounded,
      title: 'Register your startup',
      message:
          'Set up your verified startup profile to start posting '
          'opportunities for ALU students.',
      action: ElevatedButton(
        onPressed: () => context.push(AppRoutes.registerStartup),
        child: const Text('Get started'),
      ),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({required this.startup});

  final Startup startup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final AsyncValue<List<Opportunity>> opportunities = ref.watch(
      myOpportunitiesProvider,
    );
    final List<Application> applicants =
        ref.watch(startupApplicationsProvider).value ?? <Application>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: <Widget>[
        Row(
          children: <Widget>[
            AppAvatar(label: startup.initials, square: true, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(startup.name, style: text.titleLarge),
                  const SizedBox(height: 4),
                  VerificationStatusPill(status: startup.verificationStatus),
                ],
              ),
            ),
            IconButton(
              onPressed: () => context.push(AppRoutes.editStartup),
              icon: const Icon(Icons.edit_outlined),
              color: AppColors.inkMuted,
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (startup.verificationStatus == VerificationStatus.pending)
          _VerificationPending(startup: startup),
        if (startup.isVerified) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _StatCard(
                  label: 'Open roles',
                  value: (opportunities.value ?? <Opportunity>[])
                      .where((Opportunity o) => o.isOpen)
                      .length
                      .toString(),
                  icon: Icons.work_outline_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Applicants',
                  value: applicants.length.toString(),
                  icon: Icons.people_outline_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Text('Your opportunities', style: text.titleMedium),
              const Spacer(),
              TextButton.icon(
                onPressed: () => context.push(AppRoutes.newOpportunity),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Post'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AsyncValueView<List<Opportunity>>(
            value: opportunities,
            data: (List<Opportunity> list) {
              if (list.isEmpty) {
                return _NoOpportunities();
              }
              return Column(
                children: list
                    .map(
                      (Opportunity o) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ManageOpportunityCard(
                          opportunity: o,
                          applicantCount: applicants
                              .where(
                                (Application a) => a.opportunityId == o.id,
                              )
                              .length,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _VerificationPending extends ConsumerWidget {
  const _VerificationPending({required this.startup});

  final Startup startup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.hourglass_top_rounded, color: AppColors.warning),
              const SizedBox(width: 10),
              Text(
                'Verification in review',
                style: text.titleMedium?.copyWith(color: AppColors.warning),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'The ALU ventures team is reviewing your registration code. '
            'You can post opportunities once approved.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => ref
                .read(startupControllerProvider.notifier)
                .setVerification(
                  startupId: startup.id,
                  status: VerificationStatus.verified,
                ),
            icon: const Icon(Icons.verified_rounded, size: 18),
            label: const Text('Simulate ALU approval'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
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
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _NoOpportunities extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          const Icon(Icons.post_add_rounded, size: 32, color: AppColors.inkFaint),
          const SizedBox(height: 10),
          Text(
            'Post your first opportunity',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Students will see it in their discovery feed instantly.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () => context.push(AppRoutes.newOpportunity),
            child: const Text('Create opportunity'),
          ),
        ],
      ),
    );
  }
}

class _ManageOpportunityCard extends ConsumerWidget {
  const _ManageOpportunityCard({
    required this.opportunity,
    required this.applicantCount,
  });

  final Opportunity opportunity;
  final int applicantCount;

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
            children: <Widget>[
              Expanded(
                child: Text(
                  opportunity.title,
                  style: text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Pill(
                label: opportunity.status.label,
                background: opportunity.isOpen
                    ? AppColors.successSoft
                    : AppColors.surfaceAlt,
                foreground: opportunity.isOpen
                    ? AppColors.success
                    : AppColors.inkMuted,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Icon(
                Icons.people_outline_rounded,
                size: 15,
                color: AppColors.inkFaint,
              ),
              const SizedBox(width: 5),
              Text('$applicantCount applicants', style: text.bodySmall),
              const SizedBox(width: 12),
              const Icon(
                Icons.schedule_rounded,
                size: 15,
                color: AppColors.inkFaint,
              ),
              const SizedBox(width: 5),
              Text(Formatters.deadline(opportunity.deadline), style: text.bodySmall),
            ],
          ),
          const Divider(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              TextButton.icon(
                onPressed: () => context.push(
                  AppRoutes.applicantsPath(opportunity.id),
                ),
                icon: const Icon(Icons.inbox_rounded, size: 18),
                label: const Text('Applicants'),
              ),
              TextButton.icon(
                onPressed: () => context.push(
                  AppRoutes.editOpportunityPath(opportunity.id),
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                onPressed: () => ref
                    .read(opportunityControllerProvider.notifier)
                    .setStatus(
                      opportunity: opportunity,
                      status: opportunity.isOpen
                          ? OpportunityStatus.closed
                          : OpportunityStatus.open,
                    ),
                icon: Icon(
                  opportunity.isOpen
                      ? Icons.lock_outline_rounded
                      : Icons.lock_open_rounded,
                  size: 18,
                ),
                label: Text(opportunity.isOpen ? 'Close' : 'Reopen'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
