import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/widgets/pill.dart';
import 'package:catalyst/models/enums.dart';
import 'package:flutter/material.dart';

class ApplicationStatusPill extends StatelessWidget {
  const ApplicationStatusPill({required this.status, super.key});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) colors = _colorsFor(status);
    return Pill(
      label: status.label,
      background: colors.$1,
      foreground: colors.$2,
    );
  }

  (Color, Color) _colorsFor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.submitted:
        return (AppColors.infoSoft, AppColors.info);
      case ApplicationStatus.underReview:
        return (AppColors.warningSoft, AppColors.warning);
      case ApplicationStatus.shortlisted:
        return (AppColors.primarySoft, AppColors.primary);
      case ApplicationStatus.accepted:
        return (AppColors.successSoft, AppColors.success);
      case ApplicationStatus.rejected:
        return (AppColors.dangerSoft, AppColors.danger);
      case ApplicationStatus.withdrawn:
        return (AppColors.surfaceAlt, AppColors.inkMuted);
    }
  }
}

class VerificationStatusPill extends StatelessWidget {
  const VerificationStatusPill({required this.status, super.key});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case VerificationStatus.verified:
        return const Pill(
          label: 'Verified',
          icon: Icons.verified_rounded,
          background: AppColors.successSoft,
          foreground: AppColors.success,
        );
      case VerificationStatus.pending:
        return const Pill(
          label: 'Pending review',
          icon: Icons.hourglass_top_rounded,
          background: AppColors.warningSoft,
          foreground: AppColors.warning,
        );
      case VerificationStatus.rejected:
        return const Pill(
          label: 'Rejected',
          icon: Icons.cancel_rounded,
          background: AppColors.dangerSoft,
          foreground: AppColors.danger,
        );
    }
  }
}
