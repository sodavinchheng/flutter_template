import 'package:flutter/material.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/features/auth/view/edit_user_profile/form/edit_display_name_form.dart';

class EditDisplayNameView extends StatelessWidget
    with FirebaseUserStatelessMixin, FormViewMixin {
  final VoidCallback updateView;

  EditDisplayNameView({required this.updateView}) {
    form = EditDisplayNameForm(updateView: updateView);
  }
}
