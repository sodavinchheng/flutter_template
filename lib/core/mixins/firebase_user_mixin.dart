import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';

mixin FirebaseUserStatefulMixin<T extends StatefulWidget> on State<T> {
  User? user = FirebaseAuthHelper.shared.getCurrentUser();

  @override
  void initState() {
    super.initState();
    user = FirebaseAuthHelper.shared.getCurrentUser();
  }

  void updateUser() {
    FirebaseAuthHelper.shared.reloadCurrentUser().then((user) {
      if (mounted)
        setState(() => this.user = FirebaseAuthHelper.shared.getCurrentUser());
    });
  }
}

mixin FirebaseUserStatelessMixin on StatelessWidget {
  final User? user = FirebaseAuthHelper.shared.getCurrentUser();
}
