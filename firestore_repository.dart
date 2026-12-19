import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreRepository {
  FirestoreRepository._();

  static final instance = FirestoreRepository._();
  final firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> collection(String name) =>
      firestore.collection(name);

  Stream<QuerySnapshot<Map<String, dynamic>>> stream(String name) {
    return collection(name).snapshots();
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

  /// Saves sample records into a collection in one batch, with fixed ids
  /// (sample-01, sample-02, ...) so running it twice never duplicates them.
  /// A marker document records that the collection has been filled, so
  /// samples the user later deletes are not added back.
  Future<void> seed(
    String collectionName,
    List<Map<String, String>> records,
    String markerId,
  ) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final batch = firestore.batch();
    for (var i = 0; i < records.length; i++) {
      final id = 'sample-${(i + 1).toString().padLeft(2, '0')}';
      batch.set(collection(collectionName).doc(id), <String, dynamic>{
        ...records[i],
        'createdBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    batch.set(collection(collectionName).doc(markerId), <String, dynamic>{
      'seeded': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return batch.commit();
  }
}
