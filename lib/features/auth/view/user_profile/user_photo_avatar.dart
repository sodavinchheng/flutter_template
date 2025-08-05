import 'package:cloud_firestore/cloud_firestore.dart' show DocumentSnapshot;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/features/auth/data/user_profile_helper.dart';

class UserPhotoAvatar extends StatelessWidget with FirebaseUserStatelessMixin {
  @override
  Widget build(BuildContext context) {
    final Widget _defaultView = CircleAvatar(
      radius: MediaQuery.of(context).size.width * 0.1,
      child: user!.photoURL != null
          ? CircularProgressIndicator(strokeWidth: 8)
          : Icon(
              Icons.account_circle,
              size: MediaQuery.of(context).size.width * 0.2,
            ),
      foregroundImage:
          user!.photoURL != null ? NetworkImage(user!.photoURL!) : null,
    );

    final Stream<DocumentSnapshot> _stream =
        UserProfileHelper.shared.fetchUserProfileDetailsFromFirestore();

    return StreamBuilder<DocumentSnapshot>(
      stream: _stream,
      builder: (context, snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.active:
            if (snapshot.hasError)
              return _defaultView;
            else if (snapshot.hasData) {
              final DocumentSnapshot _data = snapshot.data as DocumentSnapshot;

              if (!_data.exists) {
                UserProfileHelper.shared.initialUpdateUserProfile(user!);
                return _defaultView;
              }

              final String _photoURL = (_data.data() as Map<String, dynamic>)[
                      UserProfileHelper.PROFILE_FIELD_PHOTO_URL] ??
                  '';

              return _photoURL.isEmpty
                  ? _defaultView
                  : CircleAvatar(
                      radius: MediaQuery.of(context).size.width * 0.1,
                      child: user!.photoURL != null
                          ? CircularProgressIndicator(strokeWidth: 8)
                          : Icon(
                              Icons.account_circle,
                              size: MediaQuery.of(context).size.width * 0.2,
                            ),
                      foregroundImage: NetworkImage(_photoURL),
                    );
            } else
              return _defaultView;
          default:
            return _defaultView;
        }
      },
    );
  }
}
