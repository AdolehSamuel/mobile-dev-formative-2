import 'dart:async';

import 'package:catalyst/models/app_user.dart';
import 'package:catalyst/models/application.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:catalyst/models/startup.dart';
import 'package:catalyst/models/student_profile.dart';

class MockDatabase {
  MockDatabase() {
    _seed();
  }

  final Map<String, String> passwords = <String, String>{};
  final List<AppUser> users = <AppUser>[];
  final Map<String, StudentProfile> studentProfiles =
      <String, StudentProfile>{};
  final List<Startup> startups = <Startup>[];
  final List<Opportunity> opportunities = <Opportunity>[];
  final List<Application> applications = <Application>[];

  final StreamController<void> _changes = StreamController<void>.broadcast();

  Stream<T> watch<T>(T Function() selector) async* {
    yield selector();
    yield* _changes.stream.map((void _) => selector());
  }

  void notifyChanged() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  void dispose() {
    _changes.close();
  }

  void _seed() {
    final DateTime now = DateTime.now();

    final AppUser demoStudent = AppUser(
      id: 'student_demo',
      name: 'Amara Okonkwo',
      email: 'amara@alustudent.com',
      role: UserRole.student,
      headline: 'Aspiring product engineer, BEL 2026',
      createdAt: now.subtract(const Duration(days: 40)),
    );
    final AppUser founderOne = AppUser(
      id: 'founder_kobo',
      name: 'David Mensah',
      email: 'david@alustudent.com',
      role: UserRole.startup,
      headline: 'Founder at Kobo Analytics',
      createdAt: now.subtract(const Duration(days: 60)),
    );
    final AppUser founderTwo = AppUser(
      id: 'founder_verd',
      name: 'Liya Tesfaye',
      email: 'liya@alustudent.com',
      role: UserRole.startup,
      headline: 'Founder at Verdant',
      createdAt: now.subtract(const Duration(days: 25)),
    );

    users.addAll(<AppUser>[demoStudent, founderOne, founderTwo]);
    passwords['amara@alustudent.com'] = 'password123';
    passwords['david@alustudent.com'] = 'password123';
    passwords['liya@alustudent.com'] = 'password123';

    studentProfiles[demoStudent.id] = StudentProfile(
      userId: demoStudent.id,
      program: 'BSc Entrepreneurial Leadership',
      graduationYear: 2026,
      bio:
          'Third year student who loves turning rough ideas into shipped '
          'products. Comfortable across Flutter, Figma and user research.',
      skills: <String>['Flutter', 'Figma', 'User Research', 'Python'],
      portfolioUrl: 'https://amara.dev',
      bookmarkedOpportunityIds: <String>[],
    );

    final Startup kobo = Startup(
      id: 'startup_kobo',
      ownerId: founderOne.id,
      name: 'Kobo Analytics',
      tagline: 'Payment insights for African SMEs',
      description:
          'Kobo Analytics helps small merchants understand their cash flow '
          'through simple mobile dashboards. We are an ALU-incubated venture '
          'building for the next million informal businesses.',
      sector: 'Fintech',
      verificationStatus: VerificationStatus.verified,
      aluRegistrationCode: 'ALU-VEN-2043',
      website: 'https://kobo.africa',
      foundedYear: 2024,
      teamSize: 5,
      createdAt: now.subtract(const Duration(days: 58)),
    );
    final Startup verdant = Startup(
      id: 'startup_verd',
      ownerId: founderTwo.id,
      name: 'Verdant',
      tagline: 'Climate-smart farming for smallholders',
      description:
          'Verdant equips smallholder farmers with soil and weather '
          'intelligence. Incubated at the ALU Climate Lab.',
      sector: 'AgriTech',
      verificationStatus: VerificationStatus.verified,
      aluRegistrationCode: 'ALU-VEN-2071',
      website: 'https://verdant.eco',
      foundedYear: 2025,
      teamSize: 3,
      createdAt: now.subtract(const Duration(days: 24)),
    );

    startups.addAll(<Startup>[kobo, verdant]);

    opportunities.addAll(<Opportunity>[
      Opportunity(
        id: 'opp_1',
        startupId: kobo.id,
        startupName: kobo.name,
        title: 'Flutter Engineering Intern',
        summary: 'Build merchant-facing dashboards with our product team.',
        description:
            'You will own real features in our Flutter app, from a Figma '
            'handoff to a shipped release. You will pair with our lead '
            'engineer, write clean widgets, and integrate Firestore data.',
        category: RoleCategory.software,
        requiredSkills: <String>['Flutter', 'Dart', 'Firebase', 'Git'],
        workMode: WorkMode.hybrid,
        commitment: CommitmentType.partTime,
        location: 'Kigali',
        isPaid: true,
        stipend: '150 USD / month',
        positions: 2,
        status: OpportunityStatus.open,
        deadline: now.add(const Duration(days: 12)),
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      Opportunity(
        id: 'opp_2',
        startupId: kobo.id,
        startupName: kobo.name,
        title: 'Product Design Intern',
        summary: 'Shape the merchant onboarding experience end to end.',
        description:
            'We need a designer to rethink onboarding. You will run quick '
            'usability tests, design in Figma, and hand off to engineering.',
        category: RoleCategory.design,
        requiredSkills: <String>['Figma', 'User Research', 'Prototyping'],
        workMode: WorkMode.remote,
        commitment: CommitmentType.project,
        location: 'Remote',
        isPaid: false,
        stipend: 'Unpaid, certificate provided',
        positions: 1,
        status: OpportunityStatus.open,
        deadline: now.add(const Duration(days: 6)),
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Opportunity(
        id: 'opp_3',
        startupId: verdant.id,
        startupName: verdant.name,
        title: 'Growth & Community Intern',
        summary: 'Grow our farmer community across two districts.',
        description:
            'Own our WhatsApp and field community programs. You will plan '
            'campaigns, track engagement, and report weekly to founders.',
        category: RoleCategory.communityManagement,
        requiredSkills: <String>['Community', 'Content', 'Communication'],
        workMode: WorkMode.onsite,
        commitment: CommitmentType.partTime,
        location: 'Musanze',
        isPaid: true,
        stipend: '100 USD / month',
        positions: 1,
        status: OpportunityStatus.open,
        deadline: now.add(const Duration(days: 20)),
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ]);

    applications.add(
      Application(
        id: 'app_seed_1',
        opportunityId: 'opp_3',
        opportunityTitle: 'Growth & Community Intern',
        startupId: verdant.id,
        startupName: verdant.name,
        studentId: demoStudent.id,
        studentName: demoStudent.name,
        studentHeadline: demoStudent.headline ?? '',
        coverNote:
            'I ran a 200-member student club and would love to bring that '
            'energy to Verdant.',
        status: ApplicationStatus.underReview,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    );
  }
}
