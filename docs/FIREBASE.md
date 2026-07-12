# Firebase integration

Catalyst was architected to run on Firebase. During development it uses an in-memory
mock backend that implements the exact same repository interfaces, so switching to
Firebase does not change any screen, provider, or model.

## Why the swap is small

Every screen depends on an abstract interface (for example `OpportunityRepository`),
never on a concrete backend. The concrete implementation is chosen in one place:

```dart
final Provider<OpportunityRepository> opportunityRepositoryProvider =
    Provider<OpportunityRepository>(
  (Ref ref) => MockOpportunityRepository(ref.watch(mockDatabaseProvider)),
);
```

To go live, that line becomes:

```dart
final Provider<OpportunityRepository> opportunityRepositoryProvider =
    Provider<OpportunityRepository>(
  (Ref ref) => FirestoreOpportunityRepository(FirebaseFirestore.instance),
);
```

The mock streams already mirror Firestore snapshot semantics: they emit the current
snapshot immediately and re-emit on every change, which is what
`collection.snapshots()` does.

## Firestore schema

```
users/{uid}
  name: string
  email: string
  role: "student" | "startup"
  headline: string?
  photoUrl: string?
  createdAt: timestamp

studentProfiles/{uid}
  program: string
  graduationYear: number
  bio: string
  skills: string[]
  portfolioUrl: string
  bookmarkedOpportunityIds: string[]

startups/{startupId}
  ownerId: string            (uid of founder)
  name: string
  tagline: string
  description: string
  sector: string
  verificationStatus: "pending" | "verified" | "rejected"
  aluRegistrationCode: string
  website: string
  foundedYear: number
  teamSize: number
  createdAt: timestamp

opportunities/{opportunityId}
  startupId: string
  startupName: string        (denormalised for fast list rendering)
  title, summary, description: string
  category: string           (RoleCategory name)
  requiredSkills: string[]
  workMode: string
  commitment: string
  location: string
  isPaid: boolean
  stipend: string
  positions: number
  status: "open" | "closed"
  deadline: timestamp
  createdAt: timestamp

applications/{applicationId}
  opportunityId, opportunityTitle: string
  startupId, startupName: string
  studentId, studentName, studentHeadline: string
  coverNote: string
  status: "submitted" | "underReview" | "shortlisted" | "accepted" | "rejected" | "withdrawn"
  createdAt, updatedAt: timestamp
```

### Denormalisation rationale

`opportunities` stores `startupName`, and `applications` stores `opportunityTitle`,
`startupName`, `studentName`, and `studentHeadline`. This avoids client-side joins
and keeps list screens to a single query, which is the idiomatic Firestore pattern
for read-heavy mobile feeds.

### Indexes

- `opportunities` where `status == open` order by `createdAt desc`.
- `opportunities` where `startupId ==` order by `createdAt desc`.
- `applications` where `studentId ==` order by `createdAt desc`.
- `applications` where `startupId ==` order by `createdAt desc`.
- `applications` where `opportunityId ==` order by `createdAt desc`.

## Security rules (sketch)

```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {

    function isSignedIn() { return request.auth != null; }
    function isOwner(uid) { return isSignedIn() && request.auth.uid == uid; }

    match /users/{uid} {
      allow read: if isSignedIn();
      allow write: if isOwner(uid);
    }

    match /studentProfiles/{uid} {
      allow read: if isSignedIn();
      allow write: if isOwner(uid);
    }

    match /startups/{startupId} {
      allow read: if isSignedIn();
      allow create: if isOwner(request.resource.data.ownerId);
      allow update: if isOwner(resource.data.ownerId);
    }

    match /opportunities/{opportunityId} {
      allow read: if isSignedIn();
      allow create, update, delete: if isSignedIn();
    }

    match /applications/{applicationId} {
      allow read: if isSignedIn();
      allow create: if isOwner(request.resource.data.studentId);
      allow update: if isSignedIn();
    }
  }
}
```

Verification of a startup (`verificationStatus`) is an administrative action. In
production it is performed by a Cloud Function or an admin console gated to the ALU
ventures team. The demo simulates approval from the dashboard.

## Setup procedure

1. Upgrade Node to >= 18 (the Firebase CLI requires it), then:
   ```
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
2. Create a Firebase project in the console and enable Email/Password auth and
   Cloud Firestore.
3. From the project root:
   ```
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` and the platform config files.
4. Add packages:
   ```
   flutter pub add firebase_core firebase_auth cloud_firestore
   ```
5. Initialise Firebase in `main`:
   ```dart
   WidgetsFlutterBinding.ensureInitialized();
   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
   ```
6. Implement `Firestore*Repository` classes against the interfaces in
   `lib/data/repositories/` and point the providers in
   `lib/providers/repository_providers.dart` at them.
