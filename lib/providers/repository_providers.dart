import 'package:catalyst/data/firebase/firebase_auth_repository.dart';
import 'package:catalyst/data/firebase/firestore_application_repository.dart';
import 'package:catalyst/data/firebase/firestore_opportunity_repository.dart';
import 'package:catalyst/data/firebase/firestore_startup_repository.dart';
import 'package:catalyst/data/firebase/firestore_student_profile_repository.dart';
import 'package:catalyst/data/repositories/application_repository.dart';
import 'package:catalyst/data/repositories/auth_repository.dart';
import 'package:catalyst/data/repositories/opportunity_repository.dart';
import 'package:catalyst/data/repositories/startup_repository.dart';
import 'package:catalyst/data/repositories/student_profile_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<FirebaseFirestore> firestoreProvider = Provider<FirebaseFirestore>(
  (Ref ref) => FirebaseFirestore.instance,
);

final Provider<FirebaseAuth> firebaseAuthProvider = Provider<FirebaseAuth>(
  (Ref ref) => FirebaseAuth.instance,
);

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>(
  (Ref ref) => FirebaseAuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  ),
);

final Provider<StartupRepository> startupRepositoryProvider =
    Provider<StartupRepository>(
      (Ref ref) => FirestoreStartupRepository(ref.watch(firestoreProvider)),
    );

final Provider<OpportunityRepository> opportunityRepositoryProvider =
    Provider<OpportunityRepository>(
      (Ref ref) =>
          FirestoreOpportunityRepository(ref.watch(firestoreProvider)),
    );

final Provider<ApplicationRepository> applicationRepositoryProvider =
    Provider<ApplicationRepository>(
      (Ref ref) =>
          FirestoreApplicationRepository(ref.watch(firestoreProvider)),
    );

final Provider<StudentProfileRepository> studentProfileRepositoryProvider =
    Provider<StudentProfileRepository>(
      (Ref ref) =>
          FirestoreStudentProfileRepository(ref.watch(firestoreProvider)),
    );
