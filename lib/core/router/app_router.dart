import 'package:catalyst/core/router/app_routes.dart';
import 'package:catalyst/features/auth/login_screen.dart';
import 'package:catalyst/features/auth/signup_screen.dart';
import 'package:catalyst/features/onboarding/onboarding_screen.dart';
import 'package:catalyst/features/onboarding/splash_screen.dart';
import 'package:catalyst/features/profile/edit_profile_screen.dart';
import 'package:catalyst/features/shell/app_shell.dart';
import 'package:catalyst/features/startup/applicants/applicants_screen.dart';
import 'package:catalyst/features/startup/post/post_opportunity_screen.dart';
import 'package:catalyst/features/startup/profile/startup_profile_screen.dart';
import 'package:catalyst/features/startup/register/edit_startup_screen.dart';
import 'package:catalyst/features/startup/register/register_startup_screen.dart';
import 'package:catalyst/features/student/opportunity_detail/apply_screen.dart';
import 'package:catalyst/features/student/opportunity_detail/opportunity_detail_screen.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final ValueNotifier<int> refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen<AsyncValue<AppUser?>>(authStateProvider, (
    AsyncValue<AppUser?>? previous,
    AsyncValue<AppUser?> next,
  ) {
    refresh.value++;
  });

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final AsyncValue<AppUser?> auth = ref.read(authStateProvider);
      final String location = state.matchedLocation;

      if (auth.isLoading && !auth.hasValue) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final bool inAuthFlow =
          location == AppRoutes.onboarding ||
          location == AppRoutes.login ||
          location == AppRoutes.signup;
      final AppUser? user = auth.value;

      if (user == null) {
        if (location == AppRoutes.splash) {
          return AppRoutes.onboarding;
        }
        return inAuthFlow ? null : AppRoutes.onboarding;
      }

      if (location == AppRoutes.splash || inAuthFlow) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (BuildContext context, GoRouterState state) =>
            const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (BuildContext context, GoRouterState state) =>
            const AppShell(),
      ),
      GoRoute(
        path: AppRoutes.opportunityDetail,
        builder: (BuildContext context, GoRouterState state) =>
            OpportunityDetailScreen(
              opportunityId: state.pathParameters['id']!,
            ),
      ),
      GoRoute(
        path: AppRoutes.applyToOpportunity,
        builder: (BuildContext context, GoRouterState state) =>
            ApplyScreen(opportunityId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.startupProfile,
        builder: (BuildContext context, GoRouterState state) =>
            StartupProfileScreen(startupId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.registerStartup,
        builder: (BuildContext context, GoRouterState state) =>
            const RegisterStartupScreen(),
      ),
      GoRoute(
        path: AppRoutes.editStartup,
        builder: (BuildContext context, GoRouterState state) =>
            const EditStartupScreen(),
      ),
      GoRoute(
        path: AppRoutes.newOpportunity,
        builder: (BuildContext context, GoRouterState state) =>
            const PostOpportunityScreen(),
      ),
      GoRoute(
        path: AppRoutes.editOpportunity,
        builder: (BuildContext context, GoRouterState state) =>
            PostOpportunityScreen(opportunityId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.applicants,
        builder: (BuildContext context, GoRouterState state) =>
            ApplicantsScreen(opportunityId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (BuildContext context, GoRouterState state) =>
            const EditProfileScreen(),
      ),
    ],
  );
});
