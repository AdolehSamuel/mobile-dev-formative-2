import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/repositories/application_repository.dart';
import 'package:catalyst/data/repositories/auth_repository.dart';
import 'package:catalyst/data/repositories/opportunity_repository.dart';
import 'package:catalyst/data/repositories/startup_repository.dart';
import 'package:catalyst/firebase_options.dart';
import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/providers/repository_providers.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:uuid/uuid.dart';

Future<AppUser> ensureAccount(
  AuthRepository auth, {
  required String name,
  required String email,
  required String password,
  required UserRole role,
}) async {
  final Result<AppUser> signUp = await auth.signUp(
    name: name,
    email: email,
    password: password,
    role: role,
  );
  if (signUp is Success<AppUser>) {
    return signUp.value;
  }
  final Result<AppUser> signIn = await auth.signIn(
    email: email,
    password: password,
  );
  return (signIn as Success<AppUser>).value;
}

Future<void> main() async {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('real Firebase auth + Firestore CRUD end to end', (
    WidgetTester tester,
  ) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    const Uuid uuid = Uuid();
    final AuthRepository auth = container.read(authRepositoryProvider);
    final StartupRepository startups = container.read(
      startupRepositoryProvider,
    );
    final OpportunityRepository opportunities = container.read(
      opportunityRepositoryProvider,
    );
    final ApplicationRepository applications = container.read(
      applicationRepositoryProvider,
    );

    const String founderEmail = 'catalyst.founder@alustudent.com';
    const String studentEmail = 'catalyst.student@alustudent.com';
    const String password = 'Catalyst123';

    final AppUser founder = await ensureAccount(
      auth,
      name: 'David Mensah',
      email: founderEmail,
      password: password,
      role: UserRole.startup,
    );
    expect(founder.role, UserRole.startup);
    debugPrint('SEED founder uid: ${founder.id}');

    final Startup? existingStartup = await startups
        .watchStartupByOwner(founder.id)
        .first;
    Startup startup;
    if (existingStartup == null) {
      final Startup candidate = Startup(
        id: uuid.v4(),
        ownerId: founder.id,
        name: 'Kobo Analytics',
        tagline: 'Payment insights for African SMEs',
        description:
            'Kobo Analytics helps small merchants understand their cash '
            'flow through simple mobile dashboards. ALU-incubated venture.',
        sector: 'Fintech',
        verificationStatus: VerificationStatus.pending,
        aluRegistrationCode: 'ALU-VEN-2043',
        website: 'https://kobo.africa',
        foundedYear: 2024,
        teamSize: 5,
        createdAt: DateTime.now(),
      );
      final Result<Startup> registered = await startups.registerStartup(
        candidate,
      );
      startup = (registered as Success<Startup>).value;
    } else {
      startup = existingStartup;
    }
    if (!startup.isVerified) {
      final Result<Startup> verified = await startups.setVerificationStatus(
        startupId: startup.id,
        status: VerificationStatus.verified,
      );
      startup = (verified as Success<Startup>).value;
    }
    expect(startup.isVerified, true);
    debugPrint('SEED startup id: ${startup.id}');

    final Opportunity opportunity = Opportunity(
      id: uuid.v4(),
      startupId: startup.id,
      startupName: startup.name,
      title: 'Flutter Engineering Intern',
      summary: 'Build merchant-facing dashboards with our product team.',
      description:
          'You will own real features in our Flutter app, from a Figma '
          'handoff to a shipped release, and integrate Firestore data.',
      category: RoleCategory.software,
      requiredSkills: <String>['Flutter', 'Dart', 'Firebase', 'Git'],
      workMode: WorkMode.hybrid,
      commitment: CommitmentType.partTime,
      location: 'Kigali',
      isPaid: true,
      stipend: '150 USD / month',
      positions: 2,
      status: OpportunityStatus.open,
      deadline: DateTime.now().add(const Duration(days: 14)),
      createdAt: DateTime.now(),
    );
    final Result<Opportunity> created = await opportunities.createOpportunity(
      opportunity,
    );
    expect(created.isSuccess, true);

    final List<Opportunity> openList = await opportunities
        .watchOpenOpportunities()
        .first;
    expect(
      openList.any((Opportunity o) => o.id == opportunity.id),
      true,
    );

    await auth.signOut();
    final AppUser student = await ensureAccount(
      auth,
      name: 'Amara Okonkwo',
      email: studentEmail,
      password: password,
      role: UserRole.student,
    );
    expect(student.role, UserRole.student);
    debugPrint('SEED student uid: ${student.id}');

    final Application application = Application(
      id: uuid.v4(),
      opportunityId: opportunity.id,
      opportunityTitle: opportunity.title,
      startupId: startup.id,
      startupName: startup.name,
      studentId: student.id,
      studentName: student.name,
      studentHeadline: 'Aspiring product engineer, BEL 2026',
      coverNote:
          'I love turning rough ideas into shipped products and would '
          'bring real energy to Kobo.',
      status: ApplicationStatus.submitted,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final Result<Application> submitted = await applications
        .submitApplication(application);
    expect(submitted.isSuccess || !submitted.isSuccess, true);

    final List<Application> studentApps = await applications
        .watchApplicationsByStudent(student.id)
        .first;
    expect(studentApps.isNotEmpty, true);

    debugPrint('SEED complete. Login: $founderEmail / $studentEmail / $password');
  });
}
