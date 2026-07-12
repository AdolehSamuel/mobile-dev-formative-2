# Catalyst: A Mobile Platform Connecting ALU Students with Verified Student-Led Startups

Technical Report, Individual Assignment 2

Author: Michael Nwuju
Course: Mobile Application Development
Date: July 2026

---

## Abstract

Catalyst is a Flutter mobile application that connects African Leadership University
(ALU) students seeking internship experience with verified, student-led startups in
the ALU ecosystem. It addresses two linked problems: students struggle to find
meaningful early-stage experience, and student founders lack a trusted channel to
recruit peers. The application delivers authentication and onboarding, a startup
verification workflow, opportunity posting, discovery with search and filtering,
skill matching, application submission, and a real-time hiring pipeline. This report
documents the system architecture, the Firebase backend design, the Riverpod state
management approach, key workflows, user experience decisions, scalability
considerations, the testing strategy, challenges encountered, limitations, and
planned improvements.

## 1. Introduction and Problem Statement

Internship access at established organisations is competitive and scarce for many ALU
students. At the same time, student entrepreneurs on campus need support across
software development, design, marketing, operations, research, business analysis,
content creation, and community management. The two needs are complementary, yet no
focused channel exists to match them. Generic job boards do not model the trust
requirement that the prompt highlights: only startups that are genuinely recognised
at ALU should be allowed to recruit.

Catalyst is designed specifically for this context. Its guiding product principles
are trust (verification before visibility), relevance (skill-based matching rather
than a flat list), and momentum (real-time status so neither side is left guessing).

## 2. System Overview

Catalyst supports two roles that share one codebase and one backend.

- Students create a profile with a program, graduation year, bio, portfolio, and
  skills. They discover opportunities, see a per-role match score, apply with a
  cover note, bookmark roles, and track application status in real time.
- Startups register their venture with an ALU registration code, pass a verification
  step, then post and manage opportunities and move applicants through a hiring
  pipeline.

The application is role-aware: the same shell renders a different bottom navigation
and different feature set depending on the signed-in user's role.

## 3. Architecture

### 3.1 Layered design

The codebase is organised into four layers with strict dependency direction. Upper
layers depend on lower layers, never the reverse.

```
Presentation (features/)     Screens and widgets, Riverpod consumers
        |
State (providers/)           Controllers, stream/derived providers
        |
Data (data/)                 Repository interfaces + implementations
        |
Domain (models/)             Immutable, strongly typed models and enums
```

Cross-cutting concerns (theme, routing, reusable widgets, validators, formatters)
live in `core/` and are consumed by the presentation layer.

### 3.2 The repository seam

The single most important architectural decision is that every screen depends on an
abstract repository interface, not on a concrete backend. For example,
`OpportunityRepository` declares `watchOpenOpportunities()` and `createOpportunity()`
without any knowledge of where the data lives. During development the app runs on an
in-memory implementation (`MockOpportunityRepository`) that seeds realistic data and
exposes reactive streams. In production the same interface is implemented by a
Firestore-backed class.

The concrete implementation is chosen in exactly one file,
`providers/repository_providers.dart`. Because Riverpod injects the repository, the
migration from mock to Firebase does not touch a single screen, model, or controller.
This is the seam that makes the system both testable today and scalable tomorrow.

### 3.3 Reactive mock backend

The mock backend was written to mirror Firestore semantics rather than to be a
shortcut. Each collection query returns a stream that emits the current snapshot
immediately and re-emits on every subsequent mutation, which is exactly what
`collection.snapshots()` provides in Cloud Firestore. This is implemented with a
single change notifier and per-query selector functions:

```dart
Stream<T> watch<T>(T Function() selector) async* {
  yield selector();
  yield* _changes.stream.map((void _) => selector());
}
```

Because the mock and Firestore share the same streaming contract, the real-time
behaviour demonstrated during development is identical to production behaviour.

## 4. State Management

Catalyst uses Riverpod. Riverpod was chosen over alternatives because it offers
compile-time-safe dependency injection, first-class support for asynchronous and
streamed state, and a clear separation between where state lives (providers) and
where it is consumed (widgets). It also makes the repository seam trivial to express
and to override in tests.

### 4.1 Provider taxonomy

The application uses each provider type deliberately:

- `Provider` for dependency injection of repositories and for derived selectors, for
  example `filteredOpportunitiesProvider`, which combines the opportunity stream with
  the current filter.
- `StreamProvider` for reactive reads such as `openOpportunitiesProvider`,
  `myApplicationsProvider`, and `startupApplicationsProvider`. These are the source of
  the app's real-time behaviour.
- `NotifierProvider` for synchronous UI state, specifically the discovery filter
  (`OpportunityFilterController`).
- `AsyncNotifier` controllers for mutations (`AuthController`, `OpportunityController`,
  `ApplicationController`, `StartupController`, `ProfileController`). Each exposes
  loading and error state to the UI and returns a typed `Result` internally.

### 4.2 How state propagates

Consider a startup advancing an applicant from "submitted" to "under review". The UI
calls `ApplicationController.setStatus`. The controller sets its state to
`AsyncLoading`, calls the repository, and the repository mutates the store and fires a
change event. Every `StreamProvider` watching applications recomputes and emits a new
list. The student's "My applications" screen, the startup's applicant pipeline, and
the dashboard counters all rebuild automatically, with no manual refresh and no
imperative cross-screen messaging. This one-directional, source-of-truth flow is what
keeps the workflow consistent across screens.

### 4.3 Error handling

Repository mutations return a sealed `Result<T>` type (`Success` or `Failure`). The
controllers translate a `Failure` into an `AsyncError` that screens surface as a
snackbar, while validation is handled at the form layer before any call is made. This
keeps user-facing error messages explicit and typed rather than relying on thrown
exceptions.

## 5. Firebase Backend Design

The application runs on Firebase Authentication (Email/Password) and Cloud Firestore
in project `my-catalyst-alu`. An in-memory backend implementing the same repository
interfaces is retained for tests and offline development, and the two are
interchangeable through a single provider file. The schema and migration notes are in
`docs/FIREBASE.md`.

### 5.1 Collections

Five top-level collections model the domain: `users`, `studentProfiles`, `startups`,
`opportunities`, and `applications`. Full field-level schemas are in
`docs/FIREBASE.md`.

### 5.2 Denormalisation

Firestore is a document store optimised for reads, so the schema denormalises the
few fields that list screens need. `opportunities` carries `startupName`, and
`applications` carries `opportunityTitle`, `startupName`, `studentName`, and
`studentHeadline`. This lets every list screen render from a single query with no
client-side joins, which is the idiomatic pattern for read-heavy mobile feeds.

### 5.3 Security and verification

Security rules restrict profile and startup writes to their owner, allow authenticated
reads, and require that an application's `studentId` matches the authenticated user on
create. Startup verification is modelled as an administrative action: in production it
is performed by the ALU ventures team through an admin surface or a Cloud Function.
The demo simulates approval from the startup dashboard so the full lifecycle can be
shown end to end.

## 6. Key Workflows

### 6.1 Authentication and onboarding

New users choose a role during sign up. Email validation enforces the
`@alustudent.com` domain, which is the first layer of the trust model. After sign in,
a go_router redirect driven by the authentication stream sends the user to the correct
destination, and the role determines which navigation and features load.

### 6.2 Startup verification

A newly registered startup begins in the `pending` state and cannot post
opportunities. Once approved it becomes `verified`, gains a verification badge visible
to students, and unlocks posting. This guarantees that every opportunity in the
discovery feed originates from an ALU-recognised venture.

### 6.3 Discovery, matching, and application

Students search by free text across titles, startups, and skills, filter by category,
work mode, and paid status, and see a match score computed from the overlap between
their skills and the role's required skills. Applying captures a cover note and is
protected against duplicates. The moment an application is submitted it appears in the
startup's pipeline.

### 6.4 Hiring pipeline

Startups move each applicant through submitted, under review, shortlisted, and
accepted or rejected. Students see these transitions on their own tracking screen in
real time.

## 7. User Experience Design

The interface was designed as a focused product rather than a generic CRUD form set.
Decisions of note:

- A custom design system (typography pairing of Sora for headings and Inter for body,
  a restrained colour palette, consistent radii and spacing) rather than default
  Material styling, so the app reads as a deliberate product.
- Role-appropriate information hierarchy. Students see a discovery-first home, startups
  see a dashboard-first home with stats and quick actions.
- Trust signals surfaced where decisions are made: verification badges appear on cards,
  detail screens, and startup profiles.
- Every asynchronous surface has explicit loading, empty, and error states through a
  single reusable `AsyncValueView`, so the app never shows a blank or frozen screen.
- Match indicators and owned-skill highlighting help students self-select into roles
  they are likely to succeed in, reducing low-quality applications for startups.

## 8. Scalability and Maintainability

- The repository seam allows the backend to change (mock, Firestore, or a future REST
  service) without touching the presentation or state layers.
- Denormalised Firestore documents and single-query list screens keep read costs flat
  as data grows, and the documented composite indexes support the exact query shapes
  the app issues.
- Feature-first folder organisation means a new capability is added as a self-contained
  folder without disturbing existing features.
- Strong typing throughout (explicit types, sealed results, enums with safe parsing)
  catches errors at compile time and keeps the code approachable for new contributors.
- Reusable widgets (cards, pills, status indicators, empty states) enforce visual
  consistency and reduce duplication.

## 9. Testing Strategy

Testing operates at two levels. Unit tests cover the pure business logic that is most
error prone and most important to correctness: the skill match scoring algorithm and
the opportunity filter engine, including case-insensitivity, category and work-mode
filtering, and paid-only filtering. An end-to-end integration test then runs against
the real Firebase backend on a simulator: it creates a startup and a student account,
registers and verifies a startup, posts an opportunity, submits an application, and
reads all of it back through Firestore streams. A second integration test signs in and
captures live screenshots of the discovery feed. All tests pass on the iOS Simulator.

## 10. Challenges and How They Were Overcome

- Building real-time behaviour without a live backend. The solution was to design the
  mock backend around Firestore's snapshot streaming contract, so the development
  experience and the production behaviour converge rather than diverge.
- Riverpod 3 API differences. The newer release renames and reserves some members (for
  example `AsyncNotifier.update`), which surfaced as override conflicts. These were
  resolved by adopting the modern `Notifier` and `AsyncNotifier` APIs and renaming
  controller methods to avoid reserved names.
- Loading indicators and deterministic tests. Continuously animating spinners prevent a
  naive settle from completing in widget tests, so the integration walkthrough advances
  time with fixed pump durations around each asynchronous step.
- Keeping the UI honest under latency. Artificial latency in the mock exposed missing
  loading and empty states early, which led to the single `AsyncValueView` abstraction
  used everywhere.

## 11. Limitations

- Verification is simulated from the dashboard rather than performed by a real ALU
  admin service or Cloud Function.
- There is no push notification or messaging feature yet, and media uploads (logos,
  avatars) are represented by generated initials.

## 12. Future Improvements

- Enable the Firestore and Firebase Authentication implementations behind the existing
  repository interfaces.
- Add an admin console or Cloud Function for genuine startup verification.
- Introduce in-app messaging, interview scheduling, and push notifications for status
  changes.
- Expand matching from skill overlap to a weighted recommendation that also considers
  category, availability, and past applications.

## 13. Lessons Learned

The most valuable lesson was that investing in a clean seam between the UI and the
data source pays for itself immediately. It made the app testable, made real-time
behaviour easy to reason about, and turned what is usually a risky backend migration
into a one-file change. Designing the mock to honour the production contract, rather
than cutting corners, meant the architecture was validated continuously rather than
only at the end.

## References

[1] Google, "Flutter documentation," 2026. [Online]. Available: https://docs.flutter.dev

[2] Google, "Cloud Firestore documentation," 2026. [Online]. Available:
https://firebase.google.com/docs/firestore

[3] R. Rousselet, "Riverpod documentation," 2026. [Online]. Available:
https://riverpod.dev

## Appendix: Screenshots

Onboarding, login, discovery, opportunity detail, application tracking, and the
startup dashboard and pipeline are included in `docs/screenshots/`.
