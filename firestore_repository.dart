import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreRepository {
  FirestoreRepository._();

  static final instance = FirestoreRepository._();
  final firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> collection(String name) =>
      firestore.collection(name);

  /// Only the records the signed-in person created (each user sees their own).
  Stream<QuerySnapshot<Map<String, dynamic>>> stream(String name) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '-';
    return collection(name).where('createdBy', isEqualTo: uid).snapshots();
  }

  Future<void> add(String collectionName, Map<String, dynamic> data) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return collection(collectionName).add({
      ...data,
      'createdBy': uid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> update(
    String collectionName,
    String documentId,
    Map<String, dynamic> data,
  ) {
    return collection(collectionName)
        .doc(documentId)
        .update({...data, 'updatedAt': FieldValue.serverTimestamp()});
  }

  Future<void> delete(String collectionName, String documentId) {
    return collection(collectionName).doc(documentId).delete();
  }

  /// Saves the signed-in user's own copy of the sample records in one batch.
  /// Ids are fixed per user (sample-<uid>-01, ...) so running it twice never
  /// duplicates them. A marker document (<markerPrefix>_<uid>) records that
  /// this user's collection has been filled, so samples the user later
  /// deletes are not added back.
  Future<void> seed(
    String collectionName,
    List<Map<String, String>> records,
    String markerPrefix,
  ) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Future<void>.value();
    final batch = firestore.batch();
    for (var i = 0; i < records.length; i++) {
      final id = 'sample-$uid-${(i + 1).toString().padLeft(2, '0')}';
      batch.set(collection(collectionName).doc(id), <String, dynamic>{
        ...records[i],
        'createdBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    batch.set(
      collection(collectionName).doc('${markerPrefix}_$uid'),
      <String, dynamic>{
        'seeded': true,
        'createdBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
    return batch.commit();
  }
}
