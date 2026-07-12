import 'package:catalyst/core/router/app_routes.dart';
import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/core/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const BrandMark(size: 38),
              const Spacer(),
              Text(
                'Where ALU talent meets\nverified student startups.',
                style: text.displaySmall?.copyWith(height: 1.2),
              ),
              const SizedBox(height: 14),
              Text(
                'Discover real internships and gigs from ventures your '
                'peers are building, and apply in a couple of taps.',
                style: text.bodyLarge?.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: 32),
              const _Highlight(
                icon: Icons.verified_rounded,
                title: 'Verified startups only',
                subtitle: 'Every venture is checked against ALU registration.',
              ),
              const SizedBox(height: 16),
              const _Highlight(
                icon: Icons.auto_awesome_rounded,
                title: 'Skill-matched opportunities',
                subtitle: 'See how well each role fits your profile.',
              ),
              const SizedBox(height: 16),
              const _Highlight(
                icon: Icons.track_changes_rounded,
                title: 'Track every application',
                subtitle: 'Follow your status update in real time.',
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => context.push(AppRoutes.signup),
                child: const Text('Get started'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push(AppRoutes.login),
                child: const Text('I already have an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: text.titleMedium),
              const SizedBox(height: 2),
              Text(subtitle, style: text.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
