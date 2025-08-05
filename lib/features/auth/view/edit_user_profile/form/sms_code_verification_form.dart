import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/functions/string_helper.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/text_field_helper.dart';

class SmsCodeVerificationForm extends StatefulWidget {
  final VoidCallback updateView;
  final String phoneNumber;
  final FirebaseAuthResponse result;

  SmsCodeVerificationForm({
    required this.updateView,
    required this.phoneNumber,
    required this.result,
  });

  @override
  _SmsCodeVerificationFormState createState() =>
      _SmsCodeVerificationFormState();
}

class _SmsCodeVerificationFormState extends State<SmsCodeVerificationForm>
    with FormStatefulMixin {
  final _smsCodeController = TextEditingController();

  void _onAutoVerificationComplete(PhoneAuthCredential credential) =>
      _smsCodeController.text = credential.smsCode ?? '';

  @override
  void initState() {
    super.initState();
    FirebaseAuthHelper.shared.onAutoVerificationComplete =
        _onAutoVerificationComplete;
  }

  @override
  void dispose() {
    super.dispose();
    FirebaseAuthHelper.shared.onAutoVerificationComplete = null;
  }

  @override
  Future<void> onFormCompleted(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      FirebaseAuthResponse? _result;

      showLoadingDialog(
        context: context,
        loadingMessage: 'Linking With Phone Number',
        asyncFunction: () async {
          _result =
              await FirebaseAuthHelper.shared.verifyPhoneNumberWithSmsCode(
            verificationId: widget.result
                .extraInfo![FirebaseAuthHelper.PHONE_AUTH_VERIFICATION_ID],
            smsCode: _smsCodeController.text,
          );
        },
        onDismissed: () {
          if (_result!.isSuccessful()) {
            showAlertDialog(
              context: context,
              title: 'Success',
              message:
                  'You Have Successfully Linked Your Phone Number To Your Account',
              onDismissed: () {
                popToFirstRoute(context);
                widget.updateView();
              },
              dismissText: 'Okay',
            );
          } else {
            FirebaseAuthErrorMessage _errorMessage = _result!.errorMessage!;
            showAlertDialog(
              context: context,
              title: _errorMessage.title,
              message: _errorMessage.message,
              dismissText: 'Okay',
              onDismissed: () {
                _smsCodeController.clear();

                if (_errorMessage.message
                    .toLowerCase()
                    .contains('already in use')) Navigator.of(context).pop();
              },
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
              'SMS Verification Code',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 10),
            Text(
              'A Text Message Was Sent To ${widget.phoneNumber}.',
              textAlign: TextAlign.center,
            ),
            Text(
              'Please Enter The 6 Digit Code That Was Provided.',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            createPinCodeTextField(
              context: context,
              length: 6,
              controller: _smsCodeController,
              obscureText: false,
              enableAutofill: true,
              validator: (value) {
                if (value != null && value.isNotEmpty && !value.isNumeric())
                  return 'SMS Verification Code Should Be A Number';

                return null;
              },
              onCompleted: (value) => onFormCompleted(context),
            ),
          ],
        ),
      ),
    );
  }
}
