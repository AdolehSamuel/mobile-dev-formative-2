import 'package:catalyst/core/theme/app_colors.dart';
import 'package:catalyst/features/profile/profile_screen.dart';
import 'package:catalyst/features/startup/applicants/startup_inbox_screen.dart';
import 'package:catalyst/features/startup/dashboard/startup_dashboard_screen.dart';
import 'package:catalyst/features/student/applications/my_applications_screen.dart';
import 'package:catalyst/features/student/bookmarks/bookmarks_screen.dart';
import 'package:catalyst/features/student/discover/discover_screen.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class _Tab {
  const _Tab({
    required this.screen,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final Widget screen;
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  List<_Tab> _tabsFor(AppUser user) {
    if (user.isStartup) {
      return const <_Tab>[
        _Tab(
          screen: StartupDashboardScreen(),
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard_rounded,
          label: 'Dashboard',
        ),
        _Tab(
          screen: StartupInboxScreen(),
          icon: Icons.inbox_outlined,
          activeIcon: Icons.inbox_rounded,
          label: 'Applicants',
        ),
        _Tab(
          screen: ProfileScreen(),
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
          label: 'Profile',
        ),
      ];
    }
    return const <_Tab>[
      _Tab(
        screen: DiscoverScreen(),
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
        label: 'Discover',
      ),
      _Tab(
        screen: MyApplicationsScreen(),
        icon: Icons.description_outlined,
        activeIcon: Icons.description_rounded,
        label: 'Applications',
      ),
      _Tab(
        screen: BookmarksScreen(),
        icon: Icons.bookmark_border_rounded,
        activeIcon: Icons.bookmark_rounded,
        label: 'Saved',
      ),
      _Tab(
        screen: ProfileScreen(),
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profile',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final AppUser? user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
      );
    }

    final List<_Tab> tabs = _tabsFor(user);
    final int safeIndex = _index.clamp(0, tabs.length - 1);

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: tabs.map((_Tab tab) => tab.screen).toList(),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List<Widget>.generate(tabs.length, (int i) {
                final _Tab tab = tabs[i];
                final bool selected = i == safeIndex;
                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _index = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            selected ? tab.activeIcon : tab.icon,
                            color: selected
                                ? AppColors.primary
                                : AppColors.inkFaint,
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tab.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.inkFaint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
