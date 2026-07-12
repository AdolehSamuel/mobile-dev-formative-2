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

class ApplicantsScreen extends ConsumerWidget {
  const ApplicantsScreen({required this.opportunityId, super.key});

  final String opportunityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Application>> applications = ref.watch(
      applicationsByOpportunityProvider(opportunityId),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Applicants')),
      body: AsyncValueView<List<Application>>(
        value: applications,
        data: (List<Application> list) {
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.inbox_rounded,
              title: 'No applicants yet',
              message:
                  'When students apply, they will appear here for you to '
                  'review and move through your pipeline.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            itemCount: list.length,
            separatorBuilder: (BuildContext _, int _) =>
                const SizedBox(height: 12),
            itemBuilder: (BuildContext context, int index) =>
                _ApplicantCard(application: list[index]),
          );
        },
      ),
    );
  }
}

class _ApplicantCard extends ConsumerWidget {
  const _ApplicantCard({required this.application});

  final Application application;

  Future<void> _setStatus(WidgetRef ref, ApplicationStatus status) async {
    await ref.read(applicationControllerProvider.notifier).setStatus(
      applicationId: application.id,
      status: status,
    );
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
              AppAvatar(label: _initials(application.studentName), size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(application.studentName, style: text.titleMedium),
                    if (application.studentHeadline.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        application.studentHeadline,
                        style: text.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              ApplicationStatusPill(status: application.status),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              application.coverNote,
              style: text.bodyMedium?.copyWith(height: 1.4),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Applied ${Formatters.relativeDate(application.createdAt)}',
            style: text.bodySmall,
          ),
          if (!application.status.isTerminal) ...<Widget>[
            const Divider(height: 22),
            _PipelineActions(
              status: application.status,
              onAdvance: (ApplicationStatus next) => _setStatus(ref, next),
              onReject: () => _setStatus(ref, ApplicationStatus.rejected),
              onAccept: () => _setStatus(ref, ApplicationStatus.accepted),
            ),
          ],
        ],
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

class _PipelineActions extends StatelessWidget {
  const _PipelineActions({
    required this.status,
    required this.onAdvance,
    required this.onReject,
    required this.onAccept,
  });

  final ApplicationStatus status;
  final ValueChanged<ApplicationStatus> onAdvance;
  final VoidCallback onReject;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final ApplicationStatus? next = _nextStage(status);
    return Row(
      children: <Widget>[
        Expanded(
          child: OutlinedButton(
            onPressed: onReject,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.dangerSoft),
              minimumSize: const Size.fromHeight(44),
            ),
            child: const Text('Reject'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: next == null
                ? onAccept
                : () => onAdvance(next),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
            child: Text(_advanceLabel(status)),
          ),
        ),
      ],
    );
  }

  ApplicationStatus? _nextStage(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.submitted:
        return ApplicationStatus.underReview;
      case ApplicationStatus.underReview:
        return ApplicationStatus.shortlisted;
      case ApplicationStatus.shortlisted:
        return null;
      case ApplicationStatus.accepted:
      case ApplicationStatus.rejected:
      case ApplicationStatus.withdrawn:
        return null;
    }
  }

  String _advanceLabel(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.submitted:
        return 'Start review';
      case ApplicationStatus.underReview:
        return 'Shortlist';
      case ApplicationStatus.shortlisted:
        return 'Accept';
      case ApplicationStatus.accepted:
      case ApplicationStatus.rejected:
      case ApplicationStatus.withdrawn:
        return 'Accept';
    }
  }
}
