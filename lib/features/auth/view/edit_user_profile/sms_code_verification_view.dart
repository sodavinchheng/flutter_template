import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/features/auth/view/edit_user_profile/form/sms_code_verification_form.dart';

class SmsCodeVerificationView extends StatelessWidget with FormViewMixin {
  final VoidCallback updateView;
  final String phoneNumber;
  final FirebaseAuthResponse result;

  SmsCodeVerificationView({
    required this.updateView,
    required this.phoneNumber,
    required this.result,
  }) {
    form = SmsCodeVerificationForm(
      updateView: updateView,
      phoneNumber: phoneNumber,
      result: result,
    );
  }
}
