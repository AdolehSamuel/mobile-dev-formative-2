import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/repositories/startup_repository.dart';
import 'package:catalyst/models/enums.dart';
import 'package:catalyst/models/startup.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreStartupRepository implements StartupRepository {
  FirestoreStartupRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _startups =>
      _firestore.collection('startups');

  @override
  Stream<List<Startup>> watchVerifiedStartups() {
    return _startups.snapshots().map((QuerySnapshot<Map<String, dynamic>> snap) {
      final List<Startup> verified = snap.docs
          .map(
            (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                Startup.fromMap(doc.data()),
          )
          .where((Startup startup) => startup.isVerified)
          .toList()
        ..sort(
          (Startup a, Startup b) =>
              a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      return verified;
    });
  }

  @override
  Stream<Startup?> watchStartupByOwner(String ownerId) {
    return _startups
        .where('ownerId', isEqualTo: ownerId)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snap) {
          if (snap.docs.isEmpty) {
            return null;
          }
          return Startup.fromMap(snap.docs.first.data());
        });
  }

  @override
  Stream<Startup?> watchStartupById(String startupId) {
    return _startups.doc(startupId).snapshots().map((
      DocumentSnapshot<Map<String, dynamic>> doc,
    ) {
      final Map<String, dynamic>? data = doc.data();
      return data == null ? null : Startup.fromMap(data);
    });
  }

  @override
  Future<Startup?> getStartupById(String startupId) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _startups
        .doc(startupId)
        .get();
    final Map<String, dynamic>? data = doc.data();
    return data == null ? null : Startup.fromMap(data);
  }

  @override
  Future<Result<Startup>> registerStartup(Startup startup) async {
    try {
      final QuerySnapshot<Map<String, dynamic>> existing = await _startups
          .where('ownerId', isEqualTo: startup.ownerId)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) {
        return const Failure<Startup>(
          'You already registered a startup on Catalyst.',
        );
      }
      await _startups.doc(startup.id).set(startup.toMap());
      return Success<Startup>(startup);
    } on FirebaseException catch (error) {
      return Failure<Startup>(error.message ?? 'Could not register startup.');
    }
  }

  @override
  Future<Result<Startup>> updateStartup(Startup startup) async {
    try {
      await _startups.doc(startup.id).set(startup.toMap());
      return Success<Startup>(startup);
    } on FirebaseException catch (error) {
      return Failure<Startup>(error.message ?? 'Could not update startup.');
    }
  }

  @override
  Future<Result<Startup>> setVerificationStatus({
    required String startupId,
    required VerificationStatus status,
  }) async {
    try {
      await _startups.doc(startupId).update(<String, dynamic>{
        'verificationStatus': status.name,
      });
      final Startup? updated = await getStartupById(startupId);
      if (updated == null) {
        return const Failure<Startup>('Startup not found.');
      }
      return Success<Startup>(updated);
    } on FirebaseException catch (error) {
      return Failure<Startup>(error.message ?? 'Could not update status.');
    }
  }
}
