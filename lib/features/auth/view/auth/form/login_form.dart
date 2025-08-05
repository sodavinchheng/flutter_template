import 'package:email_validator/email_validator.dart';
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/constants/app.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/mixins/form_mixin.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/ink_well_helper.dart';
import 'package:flutter_template/core/widgets/text_field_helper.dart';
import 'package:flutter_template/core/views/web_view/web_view_with_loading_indicator.dart';
import 'package:flutter_template/features/auth/view/auth/forgot_password_view.dart';

class LoginForm extends StatelessWidget with FormStatelessMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final TabController tabController;
  final VoidCallback updateView;

  LoginForm({required this.tabController, required this.updateView});

  @override
  Future<void> onFormCompleted(BuildContext context) async {
    if (formKey.currentState!.validate()) {
      FirebaseAuthResponse? _result;

      await showLoadingDialog(
        context: context,
        loadingMessage: 'Signing In',
        asyncFunction: () async {
          _result = await FirebaseAuthHelper.shared.signInWithFirebase(
            email: _emailController.text,
            password: _passwordController.text,
          );
        },
        onDismissed: () {
          if (_result!.isSuccessful()) {
            updateView();
            showAlertDialog(
              context: context,
              title: 'Signed In Successfully',
              message: 'Welcome To Flutter Template',
              onDismissed: () => popToFirstRoute(context),
              dismissText: 'Okay',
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
    }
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
              'Login',
              style:
                  TextStyle(fontSize: MediaQuery.of(context).size.width * 0.1),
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
              onSubmit: (value) => onFormCompleted(context),
              controller: _passwordController,
              labelText: 'Password',
              helperText: 'Enter Your Password Here',
              obscureText: true,
              validator: (value) {
                if (value == null || value.isEmpty)
                  return 'Password Cannot Be Empty';

                return null;
              },
            ),
            Container(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  createInkWell(
                    onTap: () => pushToRoute(
                      context: context,
                      title: 'Forgot Password',
                      fullScreenDialog: false,
                      view: ForgotPasswordView(),
                    ),
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => onFormCompleted(context),
              child: Text(
                'Sign In',
                style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width * 0.045),
              ),
            ),
            Container(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Dont Have An Account?'),
                  TextButton(
                    onPressed: () => tabController.animateTo(1),
                    child: Text('Register Now'),
                  )
                ],
              ),
            ),
            SizedBox(height: 20),
            RichText(
              text: TextSpan(
                text: 'By Signing In, You Agree To Our ',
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
