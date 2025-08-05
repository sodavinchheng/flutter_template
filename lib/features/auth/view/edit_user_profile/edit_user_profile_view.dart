import 'package:cloud_firestore/cloud_firestore.dart' show DocumentSnapshot;
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/functions/enum_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/core/widgets/card_helper.dart';
import 'package:flutter_template/core/widgets/ink_well_helper.dart';
import 'package:flutter_template/features/auth/data/user_profile_helper.dart';
import 'package:flutter_template/features/auth/view/edit_user_profile/edit_display_name_view.dart';
import 'package:flutter_template/features/auth/view/edit_user_profile/link_with_phone_number_view.dart';
import 'package:flutter_template/features/auth/view/user_profile/user_photo_avatar.dart';

class EditProfileView extends StatelessWidget with FirebaseUserStatelessMixin {
  final VoidCallback updateView;

  EditProfileView({required this.updateView});

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic> _data = UserProfileHelper.shared.setUpProfile();

    return _ProfileView(
      data: _data,
      user: user,
      updateView: updateView,
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final User? user;
  final VoidCallback updateView;

  _ProfileCard({required this.user, required this.updateView});

  @override
  Widget build(BuildContext context) {
    return createCard(
      view: Column(
        children: [
          SizedBox(height: 10),
          UserPhotoAvatar(),
          TextButton(
            child: Text('Change Profile Picture'),
            onPressed: () => UserProfileHelper.shared.selectNewProfilePicture(
              context: context,
              user: user,
              updateView: updateView,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailItem extends StatelessWidget {
  final int index;
  final Icon icon;
  final String keyName;
  final String value;
  final bool isEditable;
  final void Function()? onTap;

  _ProfileDetailItem({
    required this.index,
    required this.icon,
    required this.keyName,
    required this.value,
    required this.isEditable,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return createInkWell(
      disabled: !isEditable,
      onTap: onTap ?? null,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: index == 0
              ? null
              : Border(
                  top: BorderSide(
                    color: Colors.grey,
                    style: BorderStyle.solid,
                    width: 0.5,
                  ),
                ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                icon,
                SizedBox(width: 5),
                Text(
                  keyName,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            SizedBox(width: 10),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: isEditable ? Colors.blue : Colors.grey,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileDetailItemStream extends StatelessWidget {
  late final Widget _defaultView;

  final int index;
  final Icon icon;
  final String keyName;
  final String value;
  final bool isEditable;
  final Stream<DocumentSnapshot> stream;
  final UserProfileFieldName objectName;
  final void Function()? onTap;

  _ProfileDetailItemStream({
    required this.index,
    required this.icon,
    required this.keyName,
    required this.value,
    required this.isEditable,
    required this.stream,
    required this.objectName,
    this.onTap,
  }) {
    _defaultView = _ProfileDetailItem(
      index: index,
      icon: icon,
      keyName: keyName,
      value: value,
      isEditable: isEditable,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.active:
            if (snapshot.hasError)
              return _defaultView;
            else if (snapshot.hasData) {
              final DocumentSnapshot _data = snapshot.data as DocumentSnapshot;
              if (!_data.exists) return _defaultView;

              final String _value = _data[getEnumRawValue(objectName)];

              return _value.isEmpty
                  ? _defaultView
                  : _ProfileDetailItem(
                      index: index,
                      icon: icon,
                      keyName: keyName,
                      value: _value,
                      isEditable: isEditable,
                      onTap: onTap,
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

class _ProfileView extends StatelessWidget {
  final Map<String, dynamic> data;
  final User? user;
  final VoidCallback updateView;

  _ProfileView({
    required this.data,
    required this.user,
    required this.updateView,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        _ProfileCard(user: user, updateView: updateView),
        createCard(
          padding: EdgeInsets.symmetric(horizontal: 5),
          view: Column(
            children: [
              _ProfileDetailItemStream(
                index: 0,
                icon: Icon(Icons.edit),
                keyName: 'Display Name',
                value: user!.displayName ?? 'No Username',
                isEditable: true,
                onTap: () => pushToRoute(
                  context: context,
                  title: 'Edit Display Name',
                  fullScreenDialog: true,
                  view: EditDisplayNameView(updateView: updateView),
                ),
                stream: data[UserProfileHelper.STREAM_USER_PROFILE_DETAIL] ??
                    Stream.empty(),
                objectName: UserProfileFieldName.name,
              ),
              _ProfileDetailItemStream(
                index: 2,
                icon: Icon(Icons.phone),
                keyName: 'Phone Number',
                value: user?.phoneNumber != null && user?.phoneNumber != ''
                    ? user!.phoneNumber!
                    : 'No Phone Number',
                isEditable:
                    user?.phoneNumber == null || user?.phoneNumber == '',
                onTap: () => pushToRoute(
                  context: context,
                  title: 'Link With Phone Number',
                  fullScreenDialog: true,
                  view: LinkWithPhoneNumberView(updateView: updateView),
                ),
                stream: data[UserProfileHelper.STREAM_USER_PROFILE_DETAIL] ??
                    Stream.empty(),
                objectName: UserProfileFieldName.phoneNumber,
              ),
              _ProfileDetailItemStream(
                index: 3,
                icon: Icon(Icons.email),
                keyName: 'Email',
                value: user?.email != null ? '${user?.email}' : 'No Email',
                isEditable: !user!.emailVerified,
                onTap: () => UserProfileHelper.shared
                    .resendEmailVerificationWithFirebase(
                  context: context,
                  user: user,
                ),
                stream: data[UserProfileHelper.STREAM_USER_PROFILE_DETAIL] ??
                    Stream.empty(),
                objectName: UserProfileFieldName.email,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
