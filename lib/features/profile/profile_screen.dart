import 'package:catalyst/core/router/app_routes.dart';
import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/widgets/app_avatar.dart';
import 'package:catalyst/core/widgets/pill.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/models/student_profile.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:catalyst/providers/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppUser? user = ref.watch(currentUserProvider);
    final TextTheme text = Theme.of(context).textTheme;
    if (user == null) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('Profile', style: text.headlineSmall),
              const Spacer(),
              IconButton(
                onPressed: () => _confirmSignOut(context, ref),
                icon: const Icon(Icons.logout_rounded),
                color: AppColors.inkMuted,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: <Widget>[
                AppAvatar(label: user.initials, size: 60),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(user.name, style: text.titleLarge),
                      const SizedBox(height: 2),
                      Text(user.email, style: text.bodySmall),
                      const SizedBox(height: 8),
                      Pill(
                        label: user.role.label,
                        background: AppColors.primarySoft,
                        foreground: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (user.isStudent)
            _StudentSection(profile: ref.watch(myProfileProvider).value),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in anytime.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }
}

class _StudentSection extends StatelessWidget {
  const _StudentSection({required this.profile});

  final StudentProfile? profile;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final StudentProfile? data = profile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text('Student profile', style: text.titleMedium),
            const Spacer(),
            TextButton.icon(
              onPressed: () => context.push(AppRoutes.editProfile),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _Field(
                label: 'Program',
                value: (data?.program.isNotEmpty ?? false)
                    ? data!.program
                    : 'Not set',
              ),
              const Divider(height: 22),
              _Field(
                label: 'Graduation year',
                value: data == null || data.graduationYear == 0
                    ? 'Not set'
                    : data.graduationYear.toString(),
              ),
              const Divider(height: 22),
              Text('Bio', style: text.bodySmall),
              const SizedBox(height: 4),
              Text(
                (data?.bio.isNotEmpty ?? false)
                    ? data!.bio
                    : 'Add a short bio so startups get to know you.',
                style: text.bodyLarge?.copyWith(
                  color: AppColors.inkMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Text('Skills', style: text.bodySmall),
              const SizedBox(height: 8),
              if ((data?.skills ?? <String>[]).isEmpty)
                Text('No skills added yet.', style: text.bodyMedium)
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: data!.skills
                      .map((String skill) => Pill(label: skill))
                      .toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      children: <Widget>[
        Text(label, style: text.bodySmall),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
