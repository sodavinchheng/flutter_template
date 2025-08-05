import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/features/auth/view/user_profile/user_not_signed_in.dart';
import 'package:flutter_template/features/auth/view/user_profile/user_settings.dart';
import 'package:flutter_template/features/auth/view/user_profile/user_signed_in.dart';

class UserAccountView extends StatefulWidget {
  @override
  _UserAccountViewState createState() => _UserAccountViewState();
}

class _UserAccountViewState extends State<UserAccountView>
    with FirebaseUserStatefulMixin {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        user == null
            ? UserNotSignedIn(updateUser: updateUser)
            : UserSignedIn(updateUser: updateUser),
        UserSettings(),
        user == null ? SizedBox() : _SignOutButton(updateUser)
      ],
    );
  }
}

class _SignOutButton extends StatelessWidget {
  final VoidCallback updateUser;

  _SignOutButton(this.updateUser);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          fixedSize: Size.fromWidth(MediaQuery.of(context).size.width * 0.9),
          padding: EdgeInsets.all(15),
        ),
        child: Text(
          'Sign Out',
          style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.045),
        ),
        onPressed: () {
          showAlertDialog(
            context: context,
            title: 'Sign Out',
            message: 'Are You Sure You Want To Sign Out?',
            dismissText: 'Cancel',
            actions: [
              TextButton(
                onPressed: () async {
                  FirebaseAuthResponse? _result;

                  Navigator.of(context).pop();

                  await showLoadingDialog(
                    context: context,
                    loadingMessage: 'Signing Out',
                    asyncFunction: () async {
                      _result = await FirebaseAuthHelper.shared
                          .signOutFromFirebase(context);
                    },
                    onDismissed: () {
                      if (_result!.isSuccessful()) {
                        updateUser();
                        showAlertDialog(
                          context: context,
                          title: 'Signed Out',
                          message: 'You Have Signed Out Successfully',
                          dismissText: 'Okay',
                        );
                      } else {
                        FirebaseAuthErrorMessage _errorMessage =
                            _result!.errorMessage!;

                        showAlertDialog(
                          context: context,
                          title: _errorMessage.title,
                          message: _errorMessage.message,
                          dismissText: 'Okay',
                        );
                      }
                    },
                  );
                },
                child: Text('Sign Out'),
              ),
            ],
          );
        },
      ),
    );
  }
}
