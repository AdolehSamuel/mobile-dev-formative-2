import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/widgets/app_avatar.dart';
import 'package:catalyst/core/widgets/async_value_view.dart';
import 'package:catalyst/core/widgets/pill.dart';
import 'package:catalyst/core/widgets/status_pill.dart';
import 'package:catalyst/features/student/discover/widgets/opportunity_card.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/opportunity_providers.dart';
import 'package:catalyst/providers/startup_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StartupProfileScreen extends ConsumerWidget {
  const StartupProfileScreen({required this.startupId, super.key});

  final String startupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Startup?> startup = ref.watch(
      startupByIdProvider(startupId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Startup')),
      body: AsyncValueView<Startup?>(
        value: startup,
        data: (Startup? value) {
          if (value == null) {
            return const Center(child: Text('Startup not found.'));
          }
          return _Body(startup: value);
        },
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.startup});

  final Startup startup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final AsyncValue<List<Opportunity>> opportunities = ref.watch(
      opportunitiesByStartupProvider(startup.id),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppAvatar(label: startup.initials, square: true, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(startup.name, style: text.headlineSmall),
                  const SizedBox(height: 4),
                  Text(startup.tagline, style: text.bodyMedium),
                  const SizedBox(height: 8),
                  VerificationStatusPill(status: startup.verificationStatus),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            Pill(label: startup.sector, icon: Icons.category_outlined),
            Pill(
              label: 'Founded ${startup.foundedYear}',
              icon: Icons.flag_outlined,
            ),
            Pill(
              label: '${startup.teamSize} people',
              icon: Icons.groups_outlined,
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text('About', style: text.titleMedium),
        const SizedBox(height: 8),
        Text(
          startup.description,
          style: text.bodyLarge?.copyWith(
            color: AppColors.inkMuted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),
        Text('Open opportunities', style: text.titleMedium),
        const SizedBox(height: 12),
        AsyncValueView<List<Opportunity>>(
          value: opportunities,
          data: (List<Opportunity> list) {
            final List<Opportunity> open = list
                .where((Opportunity o) => o.isOpen)
                .toList();
            if (open.isEmpty) {
              return Text(
                'No open roles right now.',
                style: text.bodyMedium,
              );
            }
            return Column(
              children: open
                  .map(
                    (Opportunity o) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: OpportunityCard(opportunity: o),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
