import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/text_field_helper.dart';

class ForgotPasswordForm extends StatelessWidget with FormStatelessMixin {
  final _emailController = TextEditingController();

  @override
  Future<void> onFormCompleted(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      FirebaseAuthResponse? _result;

      showLoadingDialog(
        context: context,
        loadingMessage: 'Sending Email',
        asyncFunction: () async {
          _result = await FirebaseAuthHelper.shared
              .resetPasswordWithFirebase(email: _emailController.text);
        },
        onDismissed: () {
          if (_result!.isSuccessful())
            showAlertDialog(
              context: context,
              title: 'Success',
              message:
                  'An Email Has Been Sent To You With Instructions To Reset Your Password',
              onDismissed: () => popToFirstRoute(context),
              dismissText: 'Okay',
            );
          else {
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
              'Reset Password',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 10),
            createTextField(
              type: TextInputType.emailAddress,
              onSubmit: (value) => onFormCompleted(context),
              controller: _emailController,
              labelText: 'Email',
              helperText: 'Enter Your Email Here',
              validator: (value) {
                if (value == null || value.isEmpty)
                  return 'Email Cannot Be Empty';
                else if (!EmailValidator.validate(value))
                  return 'Please Enter A Valid Email Address';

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
