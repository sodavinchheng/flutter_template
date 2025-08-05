import 'package:email_validator/email_validator.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/constants/app.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/functions/keyboard_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/functions/string_helper.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/text_field_helper.dart';
import 'package:flutter_template/core/views/web_view/web_view_with_loading_indicator.dart';

class RegisterForm extends StatelessWidget with FormStatelessMixin {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final TabController tabController;
  final VoidCallback updateView;

  RegisterForm({required this.tabController, required this.updateView});

  @override
  Future<void> onFormCompleted(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      FirebaseAuthResponse? _result;

      await showLoadingDialog(
        context: context,
        loadingMessage: 'Signing You Up',
        asyncFunction: () async {
          _result = await FirebaseAuthHelper.shared.signUpWithFirebase(
            username: _usernameController.text.trim(),
            email: _emailController.text,
            password: _passwordController.text,
          );
        },
        onDismissed: () {
          if (_result!.isSuccessful()) {
            updateView();
            showAlertDialog(
              context: context,
              title: 'Welcome To Flutter Template',
              message:
                  'An Email Has Been Sent To You With Instructions To Verify Your Email.',
              onDismissed: () async {
                await FirebaseAuthHelper.shared.signInWithFirebase(
                  email: _emailController.text,
                  password: _passwordController.text,
                );

                popToFirstRoute(context);
              },
              dismissText: 'Okay',
            );
          } else if (_result!.isHalfSuccessful()) {
            FirebaseAuthErrorMessage _errorMessage = _result!.errorMessage!;
            showAlertDialog(
              context: context,
              title: _errorMessage.title,
              message: _errorMessage.message,
              dismissText: 'Okay',
              onDismissed: () async {
                await FirebaseAuthHelper.shared.signInWithFirebase(
                  email: _emailController.text,
                  password: _passwordController.text,
                );
                popToFirstRoute(context);
              },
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
    } else
      dismissKeyboard(context);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 20),
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Register',
              style:
                  TextStyle(fontSize: MediaQuery.of(context).size.width * 0.1),
            ),
            SizedBox(height: 10),
            createTextField(
              action: TextInputAction.next,
              controller: _usernameController,
              autoValidate: true,
              onChanged: (value) {
                if (value.isEmpty) formKey.currentState!.reset();
              },
              labelText: 'Username',
              helperText: 'Enter Your Username Here',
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

                return null;
              },
            ),
            SizedBox(height: 10),
            createTextField(
              type: TextInputType.emailAddress,
              action: TextInputAction.next,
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
            createTextField(
              type: TextInputType.visiblePassword,
              action: TextInputAction.next,
              controller: _passwordController,
              labelText: 'Password',
              helperText: 'Enter Your Password Here',
              obscureText: true,
              validator: (value) {
                if (value == null || value.isEmpty || value.trim().isEmpty)
                  return 'Password Cannot Be Empty';
                else if (value != _confirmPasswordController.text)
                  return 'Passwords Do Not Match';

                return null;
              },
            ),
            SizedBox(height: 10),
            createTextField(
              type: TextInputType.visiblePassword,
              onSubmit: (value) => onFormCompleted(context),
              controller: _confirmPasswordController,
              labelText: 'Confirm Password',
              helperText: 'Re-Enter Your Password Here',
              obscureText: true,
              validator: (value) {
                if (value == null || value.isEmpty || value.trim().isEmpty)
                  return 'Password Cannot Be Empty';
                else if (value != _passwordController.text)
                  return 'Passwords Do Not Match';

                return null;
              },
            ),
            ElevatedButton(
              onPressed: () => onFormCompleted(context),
              child: Text(
                'Sign Up',
                style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.045),
              ),
            ),
            Container(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Already Have An Account?'),
                  TextButton(
                    onPressed: () => tabController.animateTo(0),
                    child: Text('Login Now'),
                  )
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                text: 'By Signing Up, You Agree To Our ',
                style: Theme.of(context).textTheme.bodySmall,
                children: <TextSpan>[
                  TextSpan(
                    text: 'Terms Of Service',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () => pushToRoute(
                            context: context,
                            title: 'Terms & Conditions',
                            fullScreenDialog: true,
                            view: WebViewWithLoadingIndicator(
                                url: AppConstants.termsAndConditionsURL),
                          ),
                  ),
                  TextSpan(text: ' & '),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () => pushToRoute(
                            context: context,
                            title: 'Privacy Policy',
                            fullScreenDialog: true,
                            view: WebViewWithLoadingIndicator(
                                url: AppConstants.privacyPolicyURL),
                          ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
