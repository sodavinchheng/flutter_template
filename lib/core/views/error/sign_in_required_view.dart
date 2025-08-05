import 'package:flutter/material.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/views/error/default_error_view.dart';
import 'package:flutter_template/features/auth/view/auth/login_or_register_view.dart';

class SignInRequiredView extends StatelessWidget {
  final String message;
  final VoidCallback updateUser;

  SignInRequiredView({required this.message, required this.updateUser});

  @override
  Widget build(BuildContext context) {
    return DefaultErrorView(
      iconData: Icons.login,
      message: message,
      button: ElevatedButton(
        child: Text('Sign In / Sign Up'),
        onPressed: () => pushToRoute(
          context: context,
          title: 'Sign In / Sign Up',
          fullScreenDialog: true,
          view: LoginOrRegisterView(updateView: updateUser),
        ),
      ),
    );
  }
}
