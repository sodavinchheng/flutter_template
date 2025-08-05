import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/functions/string_helper.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/text_field_helper.dart';
import 'package:flutter_template/features/auth/data/user_profile_helper.dart';

class EditDisplayNameForm extends StatelessWidget
    with FirebaseUserStatelessMixin, FormStatelessMixin {
  final _displayNameController = TextEditingController();

  final VoidCallback updateView;

  EditDisplayNameForm({required this.updateView});

  @override
  Future<void> onFormCompleted(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      FirebaseAuthResponse? _result;

      showLoadingDialog(
        context: context,
        loadingMessage: 'Updating Display Name',
        asyncFunction: () async {
          _result = await FirebaseAuthHelper.shared
              .updateUserInfo(displayName: _displayNameController.text.trim());
          await user!.reload();
          await UserProfileHelper.shared.updateUserProfile(
            user: user,
            field: UserProfileFieldName.name,
            value: _displayNameController.text.trim(),
          );
        },
        onDismissed: () {
          if (_result!.isSuccessful()) {
            updateView();
            showAlertDialog(
              context: context,
              title: 'Success',
              message: 'Your Display Name Has Been Changed',
              onDismissed: () => popToFirstRoute(context),
              dismissText: 'Okay',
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
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Edit Display Name',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 10),
            createTextField(
              onSubmit: (value) => onFormCompleted(context),
              autoValidate: true,
              onChanged: (value) {
                if (value.isEmpty) formKey.currentState!.reset();
              },
              controller: _displayNameController,
              labelText: 'Display Name',
              helperText: 'Enter Your New Display Name Here',
              validator: (value) {
                if (value == null || value.isEmpty)
                  return 'Display Name Cannot Be Empty';
                else if (value.trim().isEmpty)
                  return 'Username Cannot Contain Only Spaces';
                else if (value.trim().length < 3)
                  return 'Username Should Contain At Least 3 Characters';
                else if (value.isNumeric())
                  return 'Username Cannot Contain All Numbers';
                else if (value.hasSpecialCharacters())
                  return 'Username Cannot Contain Special Characters';
                else if (value.contains('  '))
                  return 'Username Cannot Contain Double Spaces';
                else if (value.trim().length > 20)
                  return 'Username Can Only Contain Up To 20 Characters';
                else if (value == user!.displayName)
                  return 'Please Enter A New Display Name';

                return null;
              },
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => onFormCompleted(context),
              child: Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
