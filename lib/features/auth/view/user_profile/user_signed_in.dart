import 'package:flutter/material.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/core/widgets/card_helper.dart';
import 'package:flutter_template/features/auth/view/edit_user_profile/edit_user_profile_view.dart';
import 'package:flutter_template/features/auth/view/user_profile/user_profile_info.dart';
import 'package:flutter_template/features/auth/view/user_profile/user_photo_avatar.dart';

class UserSignedIn extends StatelessWidget with FirebaseUserStatelessMixin {
  final VoidCallback updateUser;

  UserSignedIn({required this.updateUser});

  @override
  Widget build(BuildContext context) {
    return createCard(
      padding: EdgeInsets.symmetric(vertical: 10),
      view: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              UserPhotoAvatar(),
              Column(
                children: [
                  UserProfileInfo(),
                  SizedBox(height: 5),
                  _EditProfileButton(updateUser),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditProfileButton extends StatelessWidget {
  final VoidCallback updateUser;

  _EditProfileButton(this.updateUser);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.edit),
          SizedBox(width: 10),
          Text('Edit Profile'),
        ],
      ),
      onPressed: () => pushToRoute(
        context: context,
        title: 'Edit Profile',
        fullScreenDialog: false,
        view: EditProfileView(updateView: updateUser),
      ),
    );
  }
}
