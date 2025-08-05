import 'package:flutter/material.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/features/auth/view/edit_user_profile/form/link_with_phone_number_form.dart';

class LinkWithPhoneNumberView extends StatelessWidget
    with FirebaseUserStatelessMixin, FormViewMixin {
  final VoidCallback updateView;

  LinkWithPhoneNumberView({required this.updateView}) {
    form = LinkWithPhoneNumberForm(updateView: updateView);
  }
}
