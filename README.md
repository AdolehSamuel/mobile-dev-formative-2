# Catalyst

Catalyst connects African Leadership University (ALU) students who are looking for
internship experience with verified, student-led startups building inside the ALU
ecosystem. Startups post real opportunities, students discover and apply to them,
and both sides track progress in real time.

Built with Flutter, Riverpod, and Firebase (Authentication + Cloud Firestore). The
data layer sits behind repository interfaces, so the app runs on Firebase in
production while an in-memory backend implementing the same interfaces remains
available for tests and offline development. Switching between the two is a change to
a single file.

## Problem

Many ALU students struggle to find internships at established organisations, while
student founders on campus need help across software, design, marketing, operations,
research, and community work. Catalyst bridges that gap with a focused, mobile-first
marketplace where only ALU-recognised startups can post.

## Core features

- Email and password authentication scoped to ALU student emails, with role-aware
  onboarding (student or startup).
- Startup registration and a verification workflow. Only startups whose ALU venture
  registration is approved can publish opportunities.
- Opportunity posting with categories, skills, work mode, commitment, compensation,
  positions, and deadlines.
- Discovery feed with live full-text search, category chips, and a filter sheet
  (work mode, paid-only).
- Skill matching. Each opportunity shows a match score based on the student profile.
- One-tap apply with a cover note, plus duplicate-application protection.
- Real-time application tracking for students and a hiring pipeline for startups
  (submitted, under review, shortlisted, accepted, rejected).
- Bookmarking, editable student profiles with skills, and public startup profiles.

## Architecture

The project is layered so responsibilities stay isolated and testable.

```
lib/
  models/        Immutable, strongly typed domain models and enums.
  data/
    repositories/  Abstract repository interfaces (the contract).
    mock/          In-memory implementations with reactive streams and seed data.
  providers/     Riverpod providers: repositories, controllers, and derived state.
  core/          Theme, routing, reusable widgets, validators, utilities.
  features/      Presentation layer, one folder per feature.
```

State management uses Riverpod. Screens `watch` providers and rebuild reactively.
Reads flow through `StreamProvider`s so the UI updates the moment data changes.
Writes flow through `AsyncNotifier` controllers that expose loading and error state.

The single most important design decision is the repository seam. Every screen
depends on an abstract repository, never on a concrete backend. Swapping the mock
data layer for Firebase is a change to one file: `providers/repository_providers.dart`.

## State management at a glance

- `StreamProvider` for reactive reads (open opportunities, my applications, ...).
- `NotifierProvider` for synchronous UI state (the discovery filter).
- `AsyncNotifier` controllers for mutations, returning typed `Result` values.
- `Provider` for dependency injection of repositories and derived selectors.

## Running the app

Requirements: Flutter 3.44+, an iOS Simulator or Android emulator.

```
flutter pub get
flutter run
```

Seeded demo accounts (Firebase project `my-catalyst-alu`):

- Student: `catalyst.student@alustudent.com` / `Catalyst123`
- Startup: `catalyst.founder@alustudent.com` / `Catalyst123`

You can also create a new account from the onboarding screen. Startup accounts start
unverified and can simulate ALU approval from the dashboard.

## Testing

```
flutter test
```

Unit tests cover the pure business logic: skill match scoring and the opportunity
filter engine.

## Firebase

The app runs on Firebase project `my-catalyst-alu` with Email/Password
Authentication and Cloud Firestore. Firestore security rules live in
`firestore.rules` and are deployed with `firebase deploy --only firestore:rules`.
See `docs/FIREBASE.md` for the collection schema, the security model, and how the
repository seam keeps the mock and Firestore backends interchangeable.

Integration tests exercise the real backend end to end
(`integration_test/firebase_e2e_test.dart`): they create accounts, register and
verify a startup, post an opportunity, and submit an application, then read all of it
back through Firestore streams.
