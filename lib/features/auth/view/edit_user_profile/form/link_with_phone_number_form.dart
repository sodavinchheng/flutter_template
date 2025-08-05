import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/functions/string_helper.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/text_field_helper.dart';
import 'package:flutter_template/features/auth/view/edit_user_profile/sms_code_verification_view.dart';

class LinkWithPhoneNumberForm extends StatelessWidget
    with FirebaseUserStatelessMixin, FormStatelessMixin {
  final _phoneNumberController = TextEditingController();

  final VoidCallback updateView;

  LinkWithPhoneNumberForm({required this.updateView});

  @override
  Future<void> onFormCompleted(BuildContext context) async {
    final String _phoneNumber = _phoneNumberController.text;

    if (formKey.currentState!.validate()) {
      showPermanentLoadingDialog(
          context: context, loadingMessage: 'Sending SMS');
      await FirebaseAuthHelper.shared.linkUserWithPhoneNumber(
        phoneNumber: _phoneNumber,
        onCodeSent: (result) {
          Navigator.of(context).pop();
          pushToRoute(
            context: context,
            title: 'SMS Code Verification',
            fullScreenDialog: true,
            view: SmsCodeVerificationView(
              updateView: updateView,
              phoneNumber: _phoneNumber,
              result: result,
            ),
          );
        },
        onVerificationComplete: (result) {
          if (result.isSuccessful()) {
            showAlertDialog(
              context: context,
              title: 'Success',
              message:
                  'You Have Successfully Linked Your Phone Number To Your Account',
              dismissText: 'Okay',
              onDismissed: () => popToFirstRoute(context),
            );
          } else {
            FirebaseAuthErrorMessage _errorMessage = result.errorMessage!;
            showAlertDialog(
              context: context,
              title: _errorMessage.title,
              message: _errorMessage.message,
              dismissText: 'Okay',
            );
          }
        },
        onVerificationFailed: (result) {
          Navigator.of(context).pop();
          showAlertDialog(
            context: context,
            title: result.errorMessage!.title,
            message: result.errorMessage!.message,
            dismissText: 'Okay',
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _phoneNumberController.text = '+855';

    return Form(
      key: formKey,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Link With Phone Number',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 10),
            createTextField(
              type: TextInputType.phone,
              onSubmit: (value) => onFormCompleted(context),
              controller: _phoneNumberController,
              labelText: 'Phone Number',
              helperText: 'Enter Your Phone Number Here',
              validator: (value) {
                if (value == null || value.isEmpty)
                  return 'Phone Number Cannot Be Empty';
                else if (!value.startsWith('+855') ||
                    (![12, 13, 14].contains(value.length)) ||
                    !value.substring(0).isNumeric())
                  return 'Please Enter A Valid Phone Number\n(+855 xx xxx xxxx)';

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
