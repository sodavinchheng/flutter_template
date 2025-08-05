import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';

enum FirestoreCollectionPaths {
  devices,
  notifications,
  profile,
  users,
}

String _getFirestorePath(FirestoreCollectionPaths path) {
  final User? _user = FirebaseAuthHelper.shared.getCurrentUser();

  switch (path) {
    case FirestoreCollectionPaths.devices:
      return 'users/${_user!.uid}/devices';
    case FirestoreCollectionPaths.notifications:
      return 'users/${_user!.uid}/notifications';
    case FirestoreCollectionPaths.profile:
      return 'users/${_user!.uid}/profiles';
    case FirestoreCollectionPaths.users:
      return 'users';
  }
}

class FirestoreHelper {
  static final FirestoreHelper shared = FirestoreHelper();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference getCollectionReferenceByString({required String path}) =>
      _firestore.collection(path);

  CollectionReference getCollectionReference(
      {required FirestoreCollectionPaths path}) {
    final String _path = _getFirestorePath(path);

    return _firestore.collection(_path);
  }

  Stream<QuerySnapshot> getFirestoreCollectionSnapshot(
      {required FirestoreCollectionPaths path}) {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return Stream.empty();

    final CollectionReference _reference = getCollectionReference(path: path);

    return _reference.snapshots();
  }

  DocumentReference getDocumentReference({
    required FirestoreCollectionPaths path,
    required String docName,
  }) {
    final String _path = _getFirestorePath(path);

    return _firestore.collection(_path).doc(docName);
  }

  Stream<DocumentSnapshot> getFirestoreDocumentSnapshot({
    required FirestoreCollectionPaths path,
    required String docName,
  }) {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return Stream.empty();

    final DocumentReference _reference =
        getDocumentReference(path: path, docName: docName);

    return _reference.snapshots();
  }

  Future<void> setDocumentFields({
    required FirestoreCollectionPaths path,
    required String docName,
    required Map<String, dynamic> fields,
    bool merge = false,
  }) async {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return;

    final DocumentReference _reference =
        getDocumentReference(path: path, docName: docName);

    await _reference.set(fields, SetOptions(merge: merge));
  }

  Future<void> updateDocumentField({
    required FirestoreCollectionPaths path,
    required String docName,
    required String fieldName,
    required dynamic newValue,
  }) async {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return;

    final DocumentReference _reference =
        getDocumentReference(path: path, docName: docName);

    await _reference.update({fieldName: newValue});
  }

  Future<void> updateMultipleDocumentField({
    required FirestoreCollectionPaths path,
    required String docName,
    required Map<String, dynamic> updates,
  }) async {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return;

    final DocumentReference _reference =
        getDocumentReference(path: path, docName: docName);

    await _reference.update(updates);
  }

  Future<void> removeDocumentFromFirestore({
    required FirestoreCollectionPaths path,
    required String docName,
  }) async {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return;

    final DocumentReference _reference =
        getDocumentReference(path: path, docName: docName);

    await _reference.delete();
  }
}
