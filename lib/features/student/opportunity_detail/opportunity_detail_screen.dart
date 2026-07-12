import 'package:catalyst/core/router/app_routes.dart';
import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/formatters.dart';
import 'package:catalyst/core/widgets/app_avatar.dart';
import 'package:catalyst/core/widgets/async_value_view.dart';
import 'package:catalyst/core/widgets/pill.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/models/student_profile.dart';
import 'package:catalyst/providers/application_providers.dart';
import 'package:catalyst/providers/profile_providers.dart';
import 'package:catalyst/providers/opportunity_providers.dart';
import 'package:catalyst/providers/startup_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OpportunityDetailScreen extends ConsumerWidget {
  const OpportunityDetailScreen({required this.opportunityId, super.key});

  final String opportunityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Opportunity?> opportunity = ref.watch(
      opportunityByIdProvider(opportunityId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Opportunity')),
      body: AsyncValueView<Opportunity?>(
        value: opportunity,
        data: (Opportunity? value) {
          if (value == null) {
            return const Center(child: Text('This opportunity is no longer available.'));
          }
          return _DetailBody(opportunity: value);
        },
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.opportunity});

  final Opportunity opportunity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final StudentProfile? profile = ref.watch(myProfileProvider).value;
    final AsyncValue<bool> hasApplied = ref.watch(
      hasAppliedProvider(opportunity.id),
    );
    final AsyncValue<Startup?> startup = ref.watch(
      startupByIdProvider(opportunity.startupId),
    );
    final int matchScore = profile == null
        ? 0
        : opportunity.matchScore(profile.skills);
    final Set<String> studentSkills = (profile?.skills ?? <String>[])
        .map((String skill) => skill.toLowerCase())
        .toSet();

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppAvatar(
                    label: opportunity.startupName.substring(0, 1),
                    square: true,
                    size: 54,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(opportunity.title, style: text.headlineSmall),
                        const SizedBox(height: 4),
                        GestureDetector(
                          onTap: () => context.push(
                            AppRoutes.startupProfilePath(
                              opportunity.startupId,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Text(
                                opportunity.startupName,
                                style: text.bodyLarge?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              if (startup.value?.isVerified ?? false)
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  Pill(
                    label: opportunity.category.label,
                    background: AppColors.primarySoft,
                    foreground: AppColors.primary,
                  ),
                  Pill(label: opportunity.commitment.label, icon: Icons.timer_outlined),
                  Pill(label: opportunity.workMode.label, icon: Icons.place_outlined),
                  Pill(
                    label: opportunity.isPaid ? 'Paid' : 'Unpaid',
                    icon: Icons.payments_outlined,
                    background: opportunity.isPaid
                        ? AppColors.successSoft
                        : AppColors.surfaceAlt,
                    foreground: opportunity.isPaid
                        ? AppColors.success
                        : AppColors.inkMuted,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _InfoGrid(opportunity: opportunity),
              if (matchScore > 0) ...<Widget>[
                const SizedBox(height: 18),
                _MatchCard(score: matchScore),
              ],
              const SizedBox(height: 22),
              Text('About the role', style: text.titleMedium),
              const SizedBox(height: 8),
              Text(
                opportunity.description,
                style: text.bodyLarge?.copyWith(
                  color: AppColors.inkMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              Text('Skills they are looking for', style: text.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: opportunity.requiredSkills.map((String skill) {
                  final bool owned = studentSkills.contains(skill.toLowerCase());
                  return Pill(
                    label: skill,
                    icon: owned ? Icons.check_rounded : null,
                    background: owned
                        ? AppColors.successSoft
                        : AppColors.surfaceAlt,
                    foreground: owned
                        ? AppColors.success
                        : AppColors.inkMuted,
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        _ApplyBar(
          opportunity: opportunity,
          hasApplied: hasApplied.value ?? false,
        ),
      ],
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.opportunity});

  final Opportunity opportunity;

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
        children: <Widget>[
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: opportunity.location,
          ),
          const Divider(height: 20),
          _InfoRow(
            icon: Icons.payments_outlined,
            label: 'Compensation',
            value: opportunity.stipend,
          ),
          const Divider(height: 20),
          _InfoRow(
            icon: Icons.groups_outlined,
            label: 'Positions',
            value: '${opportunity.positions} open',
          ),
          const Divider(height: 20),
          _InfoRow(
            icon: Icons.event_outlined,
            label: 'Apply before',
            value: Formatters.fullDate(opportunity.deadline),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 19, color: AppColors.inkFaint),
        const SizedBox(width: 12),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.auto_awesome_rounded, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'You match $score% of the skills for this role.',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplyBar extends StatelessWidget {
  const _ApplyBar({required this.opportunity, required this.hasApplied});

  final Opportunity opportunity;
  final bool hasApplied;

  @override
  Widget build(BuildContext context) {
    final bool closed = !opportunity.isOpen || opportunity.isExpired;
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        14 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: hasApplied
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.check_circle_rounded, color: AppColors.success),
                const SizedBox(width: 8),
                Text(
                  'Application submitted',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ],
            )
          : closed
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.lock_clock_rounded, color: AppColors.inkFaint),
                const SizedBox(width: 8),
                Text(
                  'Applications closed',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            )
          : ElevatedButton(
              onPressed: () =>
                  context.push(AppRoutes.applyPath(opportunity.id)),
              child: const Text('Apply now'),
            ),
    );
  }
}
