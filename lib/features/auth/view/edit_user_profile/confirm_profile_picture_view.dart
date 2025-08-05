import 'dart:io' show File;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/firebase/firebase_storage_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/image_picker_helper.dart';
import 'package:flutter_template/features/auth/data/user_profile_helper.dart';

class ConfirmProfilePictureView extends StatefulWidget {
  final File? image;
  final User? user;
  final VoidCallback updateView;

  ConfirmProfilePictureView({
    required this.image,
    required this.user,
    required this.updateView,
  });

  @override
  _ConfirmProfilePictureViewState createState() =>
      _ConfirmProfilePictureViewState();
}

class _ConfirmProfilePictureViewState extends State<ConfirmProfilePictureView> {
  File? _image;

  @override
  initState() {
    super.initState();
    _image = widget.image;
  }

  Future<void> _changeProfilePicture(File? image) async {
    FirebaseAuthResponse? _result;
    String? _url;

    showLoadingDialog(
      context: context,
      loadingMessage: 'Updating Profile Picture',
      asyncFunction: () async {
        await FirebaseStorageHelper.shared.uplaodFileToFirebaseStorage(
          path: FirebaseStoragePath.userProfilePhoto,
          file: image!,
        );

        _url = await FirebaseStorageHelper.shared
            .getDownloadUrlFromFirebaseStorage(
                path: FirebaseStoragePath.userProfilePhoto);

        _result =
            await FirebaseAuthHelper.shared.updateUserInfo(photoURL: _url);

        if (_result!.isSuccessful())
          await UserProfileHelper.shared.updateUserProfile(
            user: widget.user,
            field: UserProfileFieldName.photoURL,
            value: _url!,
          );
      },
      onDismissed: () async {
        if (_result!.isSuccessful()) {
          widget.updateView();

          showAlertDialog(
            context: context,
            title: 'Success',
            message: 'Your Profile Picture Has Been Updated',
            dismissText: 'Okay',
            onDismissed: () => popToFirstRoute(context),
          );
        } else {
          FirebaseAuthErrorMessage _errorMessage = _result!.errorMessage!;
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

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            'Confirm Profile Picture',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          CircleAvatar(
            radius: MediaQuery.of(context).size.width * 0.25,
            child: CircularProgressIndicator(strokeWidth: 8),
            foregroundImage: _image != null ? FileImage(_image!) : null,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  showImagePicker(
                    context: context,
                    onImageSelected: (image, bytes, base64) {
                      setState(() => _image = image);
                    },
                  );
                },
                child: Text('Select Again'),
              ),
              ElevatedButton(
                onPressed: () => _changeProfilePicture(_image),
                child: Text('Confirm'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
