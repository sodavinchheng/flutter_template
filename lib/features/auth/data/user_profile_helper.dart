import 'package:cloud_firestore/cloud_firestore.dart' show DocumentSnapshot;
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart' show BuildContext, VoidCallback;
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/firebase/firestore_helper.dart';
import 'package:flutter_template/core/functions/enum_helper.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/image_picker_helper.dart';
import 'package:flutter_template/features/auth/view/edit_user_profile/confirm_profile_picture_view.dart';

enum UserProfileFieldName {
  email,
  name,
  phoneNumber,
  photoURL,
}

class UserProfileHelper {
  static const String DOCUMENT_NAME_PUBLIC_PROFILE = 'public';

  static const String PROFILE_FIELD_EMAIL = 'email';
  static const String PROFILE_FIELD_NAME = 'name';
  static const String PROFILE_FIELD_PHONE_NUMBER = 'phoneNumber';
  static const String PROFILE_FIELD_PHOTO_URL = 'photoURL';
  static const String PROFILE_FIELD_ROLES = 'roles';

  static const String STREAM_USER_PROFILE_DETAIL = 'userProfileDetailStream';

  static final UserProfileHelper shared = UserProfileHelper();

  Stream<DocumentSnapshot> fetchUserProfileDetailsFromFirestore() {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return Stream.empty();

    final Stream<DocumentSnapshot> _data =
        FirestoreHelper.shared.getFirestoreDocumentSnapshot(
      path: FirestoreCollectionPaths.profile,
      docName: DOCUMENT_NAME_PUBLIC_PROFILE,
    );

    return _data;
  }

  Map<String, dynamic> setUpProfile() {
    final Stream<DocumentSnapshot> _userProfileDetailStream =
        fetchUserProfileDetailsFromFirestore();

    return {
      STREAM_USER_PROFILE_DETAIL: _userProfileDetailStream,
    };
  }

  Future<void> initialUpdateUserProfile(User user) async {
    await FirestoreHelper.shared.setDocumentFields(
      path: FirestoreCollectionPaths.profile,
      docName: DOCUMENT_NAME_PUBLIC_PROFILE,
      fields: {
        PROFILE_FIELD_EMAIL: user.email ?? '',
        PROFILE_FIELD_NAME: user.displayName ?? '',
        PROFILE_FIELD_PHONE_NUMBER:
            user.phoneNumber != null && user.phoneNumber != ''
                ? user.phoneNumber
                : '',
        PROFILE_FIELD_PHOTO_URL: user.photoURL ?? '',
      },
    );
    await FirestoreHelper.shared.setDocumentFields(
      path: FirestoreCollectionPaths.users,
      docName: user.uid,
      fields: {PROFILE_FIELD_ROLES: []},
    );
  }

  Future<void> updateUserProfile({
    required User? user,
    required UserProfileFieldName field,
    required String value,
  }) async {
    final String _field = getEnumRawValue(field);

    if (_field == PROFILE_FIELD_NAME) {
      if (value != user!.displayName) {
        await FirebaseAuthHelper.shared.updateUserInfo(displayName: value);
        await user.reload();
      }
    }

    if (_field == PROFILE_FIELD_PHOTO_URL) {
      if (value != user!.photoURL) {
        await FirebaseAuthHelper.shared.updateUserInfo(photoURL: value);
        await user.reload();
      }
    }

    await FirestoreHelper.shared.updateDocumentField(
      path: FirestoreCollectionPaths.profile,
      docName: DOCUMENT_NAME_PUBLIC_PROFILE,
      fieldName: _field,
      newValue: value,
    );
  }

  void selectNewProfilePicture({
    required BuildContext context,
    required User? user,
    required VoidCallback updateView,
  }) {
    showImagePicker(
      context: context,
      onImageSelected: (image, bytes, base64) async {
        showCustomDialog(
          context: context,
          view: ConfirmProfilePictureView(
            image: image,
            user: user,
            updateView: updateView,
          ),
        );
      },
    );
  }

  void resendEmailVerificationWithFirebase({
    required BuildContext context,
    required User? user,
  }) {
    FirebaseAuthResponse? _verificationEmailSent;
    showLoadingDialog(
      context: context,
      loadingMessage: 'Sending Email',
      asyncFunction: () async {
        _verificationEmailSent =
            await FirebaseAuthHelper.shared.sendEmailVerificationWithFirebase();
      },
      onDismissed: () {
        if (_verificationEmailSent!.isSuccessful()) {
          showAlertDialog(
            context: context,
            title: 'Email Sent',
            message:
                'An Email Has Been Sent To You With Instructions To Verify Your Email.',
            dismissText: 'Okay',
          );
        } else {
          FirebaseAuthErrorMessage _errorMessage =
              _verificationEmailSent!.errorMessage!;
          showAlertDialog(
            context: context,
            title: _errorMessage.title,
            message: _errorMessage.message,
            dismissText: 'Okay',
          );
        }
      },
    );
  }
}
