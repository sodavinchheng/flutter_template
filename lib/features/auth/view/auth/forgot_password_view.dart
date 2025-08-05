import 'package:flutter/material.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/features/auth/view/auth/form/forgot_password_form.dart';

class ForgotPasswordView extends StatelessWidget with FormViewMixin {
  ForgotPasswordView() {
    form = ForgotPasswordForm();
  }
}
