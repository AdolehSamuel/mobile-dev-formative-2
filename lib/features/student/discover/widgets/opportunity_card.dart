import 'package:catalyst/core/router/app_routes.dart';
import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/utils/formatters.dart';
import 'package:catalyst/core/widgets/app_avatar.dart';
import 'package:catalyst/core/widgets/pill.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/models/student_profile.dart';
import 'package:catalyst/providers/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class OpportunityCard extends ConsumerWidget {
  const OpportunityCard({required this.opportunity, super.key});

  final Opportunity opportunity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    final StudentProfile? profile = ref.watch(myProfileProvider).value;
    final bool bookmarked =
        profile?.hasBookmarked(opportunity.id) ?? false;
    final int matchScore = profile == null
        ? 0
        : opportunity.matchScore(profile.skills);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () =>
              context.push(AppRoutes.opportunityDetailPath(opportunity.id)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppAvatar(
                      label: opportunity.startupName.substring(0, 1),
                      square: true,
                      size: 46,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            opportunity.title,
                            style: text.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  opportunity.startupName,
                                  style: text.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _BookmarkButton(
                      bookmarked: bookmarked,
                      onTap: () => ref
                          .read(profileControllerProvider.notifier)
                          .toggleBookmark(opportunity.id),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  opportunity.summary,
                  style: text.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    Pill(
                      label: opportunity.category.label,
                      background: AppColors.primarySoft,
                      foreground: AppColors.primary,
                    ),
                    Pill(
                      label: opportunity.workMode.label,
                      icon: Icons.place_outlined,
                    ),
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
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: opportunity.isExpired
                          ? AppColors.danger
                          : AppColors.inkFaint,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      Formatters.deadline(opportunity.deadline),
                      style: text.bodySmall?.copyWith(
                        color: opportunity.isExpired
                            ? AppColors.danger
                            : AppColors.inkMuted,
                      ),
                    ),
                    const Spacer(),
                    if (matchScore > 0) _MatchBadge(score: matchScore),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton({required this.bookmarked, required this.onTap});

  final bool bookmarked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      icon: Icon(
        bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        color: bookmarked ? AppColors.primary : AppColors.inkFaint,
      ),
    );
  }
}

class _MatchBadge extends StatelessWidget {
  const _MatchBadge({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final Color color = score >= 60
        ? AppColors.success
        : score >= 30
        ? AppColors.warning
        : AppColors.inkMuted;
    return Row(
      children: <Widget>[
        Icon(Icons.auto_awesome_rounded, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          '$score% match',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
