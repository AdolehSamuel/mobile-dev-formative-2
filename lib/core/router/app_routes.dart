abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';

  static const String opportunityDetail = '/opportunities/:id';
  static const String applyToOpportunity = '/opportunities/:id/apply';
  static const String startupProfile = '/startups/:id';

  static const String registerStartup = '/manage/startup/register';
  static const String editStartup = '/manage/startup/edit';
  static const String newOpportunity = '/manage/opportunities/new';
  static const String editOpportunity = '/manage/opportunities/:id/edit';
  static const String applicants = '/manage/opportunities/:id/applicants';

  static const String editProfile = '/profile/edit';

  static String opportunityDetailPath(String id) => '/opportunities/$id';
  static String applyPath(String id) => '/opportunities/$id/apply';
  static String startupProfilePath(String id) => '/startups/$id';
  static String editOpportunityPath(String id) =>
      '/manage/opportunities/$id/edit';
  static String applicantsPath(String id) =>
      '/manage/opportunities/$id/applicants';
}
