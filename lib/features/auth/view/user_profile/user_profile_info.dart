import 'package:cloud_firestore/cloud_firestore.dart' show DocumentSnapshot;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/features/auth/data/user_profile_helper.dart';

class UserProfileInfo extends StatelessWidget with FirebaseUserStatelessMixin {
  @override
  Widget build(BuildContext context) {
    final Widget _defaultView = Column(
      children: [
        Text(
          user?.displayName != null ? user!.displayName! : 'No Username',
          style: TextStyle(
            fontSize: MediaQuery.of(context).size.width * 0.05,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          user!.email != null ? user!.email! : 'No Email',
          style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.03),
        ),
      ],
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

              final String _displayName = (_data.data() as Map<String,
                      dynamic>)[UserProfileHelper.PROFILE_FIELD_NAME] ??
                  'No Name';
              final String _email = (_data.data() as Map<String, dynamic>)[
                      UserProfileHelper.PROFILE_FIELD_EMAIL] ??
                  'No Email';

              return _displayName.isEmpty || _email.isEmpty
                  ? _defaultView
                  : Column(
                      children: [
                        Text(
                          _displayName,
                          style: TextStyle(
                            fontSize: MediaQuery.of(context).size.width * 0.05,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _email,
                          style: TextStyle(
                              fontSize:
                                  MediaQuery.of(context).size.width * 0.03),
                        ),
                      ],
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
