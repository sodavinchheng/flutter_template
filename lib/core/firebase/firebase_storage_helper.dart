import 'dart:io' show File;
import 'dart:typed_data' show Uint8List;

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_template/core/constants/firebase.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';

enum FirebaseStoragePath { userProfilePhoto }

String _getFirebaseStoragePath({required FirebaseStoragePath path}) {
  final User? _user = FirebaseAuthHelper.shared.getCurrentUser();

  switch (path) {
    case FirebaseStoragePath.userProfilePhoto:
      return '${FirebaseConstants.firebaseStorageProfilePhotoPath}/${_user?.uid}';
  }
}

class FirebaseStorageHelper {
  static final FirebaseStorageHelper shared = FirebaseStorageHelper();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  Reference _getFirebaseStorageReference({required FirebaseStoragePath path}) {
    final String _path = _getFirebaseStoragePath(path: path);
    final Reference _reference = _storage.ref(_path);

    return _reference;
  }

  Future<Uint8List?> getDataFromFirebaseStorage(
      {required FirebaseStoragePath path}) async {
    final Reference _reference = _getFirebaseStorageReference(path: path);
    final Uint8List? _data = await _reference.getData();

    return _data;
  }

  Future<String?> getDownloadUrlFromFirebaseStorage(
      {required FirebaseStoragePath path}) async {
    final Reference _reference = _getFirebaseStorageReference(path: path);
    final String? _url = await _reference.getDownloadURL();

    return _url;
  }

  Future<void> uplaodFileToFirebaseStorage({
    required FirebaseStoragePath path,
    required File file,
  }) async {
    final _reference = _getFirebaseStorageReference(path: path);

    try {
      print('---Adding File To Firebase Storage---');
      await _reference.putFile(file);
      print('---Successfully Added File To Firebase Storage---');
    } on FirebaseException catch (error) {
      print('---Error When Adding File To Firebase Storage---');
      print(error.message);
    }
  }

  Future<void> uplaodFileByByteDataToFirebaseStorage({
    required FirebaseStoragePath path,
    required Uint8List bytes,
  }) async {
    final _reference = _getFirebaseStorageReference(path: path);

    try {
      print('---Adding File To Firebase Storage---');
      await _reference.putData(bytes);
      print('---Successfully Added File To Firebase Storage---');
    } on FirebaseException catch (error) {
      print('---Error When Adding File To Firebase Storage---');
      print(error.message);
    }
  }

  Future<void> uplaodFileByBase64ToFirebaseStorage({
    required FirebaseStoragePath path,
    required String base64,
  }) async {
    final _reference = _getFirebaseStorageReference(path: path);

    try {
      print('---Adding File To Firebase Storage---');
      await _reference.putString(base64);
      print('---Successfully Added File To Firebase Storage---');
    } on FirebaseException catch (error) {
      print('---Error When Adding File To Firebase Storage----');
      print(error.message);
    }
  }
}
