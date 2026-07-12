import 'package:catalyst/core/utils/result.dart';
import 'package:catalyst/data/repositories/opportunity_repository.dart';
import 'package:catalyst/models/opportunity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreOpportunityRepository implements OpportunityRepository {
  FirestoreOpportunityRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _opportunities =>
      _firestore.collection('opportunities');

  List<Opportunity> _mapDocs(QuerySnapshot<Map<String, dynamic>> snap) {
    return snap.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              Opportunity.fromMap(doc.data()),
        )
        .toList();
  }

  @override
  Stream<List<Opportunity>> watchOpenOpportunities() {
    return _opportunities.snapshots().map((
      QuerySnapshot<Map<String, dynamic>> snap,
    ) {
      final List<Opportunity> open = _mapDocs(snap)
          .where((Opportunity opportunity) => opportunity.isOpen)
          .toList()
        ..sort(
          (Opportunity a, Opportunity b) => b.createdAt.compareTo(a.createdAt),
        );
      return open;
    });
  }

  @override
  Stream<List<Opportunity>> watchOpportunitiesByStartup(String startupId) {
    return _opportunities
        .where('startupId', isEqualTo: startupId)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snap) {
          final List<Opportunity> owned = _mapDocs(snap)
            ..sort(
              (Opportunity a, Opportunity b) =>
                  b.createdAt.compareTo(a.createdAt),
            );
          return owned;
        });
  }

  @override
  Stream<Opportunity?> watchOpportunityById(String opportunityId) {
    return _opportunities.doc(opportunityId).snapshots().map((
      DocumentSnapshot<Map<String, dynamic>> doc,
    ) {
      final Map<String, dynamic>? data = doc.data();
      return data == null ? null : Opportunity.fromMap(data);
    });
  }

  @override
  Future<Opportunity?> getOpportunityById(String opportunityId) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _opportunities
        .doc(opportunityId)
        .get();
    final Map<String, dynamic>? data = doc.data();
    return data == null ? null : Opportunity.fromMap(data);
  }

  @override
  Future<Result<Opportunity>> createOpportunity(Opportunity opportunity) async {
    try {
      await _opportunities.doc(opportunity.id).set(opportunity.toMap());
      return Success<Opportunity>(opportunity);
    } on FirebaseException catch (error) {
      return Failure<Opportunity>(
        error.message ?? 'Could not create opportunity.',
      );
    }
  }

  @override
  Future<Result<Opportunity>> updateOpportunity(Opportunity opportunity) async {
    try {
      await _opportunities.doc(opportunity.id).set(opportunity.toMap());
      return Success<Opportunity>(opportunity);
    } on FirebaseException catch (error) {
      return Failure<Opportunity>(
        error.message ?? 'Could not update opportunity.',
      );
    }
  }

  @override
  Future<Result<void>> deleteOpportunity(String opportunityId) async {
    try {
      await _opportunities.doc(opportunityId).delete();
      return const Success<void>(null);
    } on FirebaseException catch (error) {
      return Failure<void>(error.message ?? 'Could not delete opportunity.');
    }
  }
}
