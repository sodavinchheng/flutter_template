import 'package:flutter/material.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/widgets/card_helper.dart';
import 'package:flutter_template/features/auth/view/auth/login_or_register_view.dart';

class UserNotSignedIn extends StatelessWidget {
  final VoidCallback updateUser;

  UserNotSignedIn({required this.updateUser});

  @override
  Widget build(BuildContext context) {
    return createCard(
      padding: EdgeInsets.symmetric(vertical: 10),
      view: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Please Sign In To Use Our Features',
            style: TextStyle(
              fontSize: MediaQuery.of(context).size.width * 0.045,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              CircleAvatar(
                radius: MediaQuery.of(context).size.width * 0.08,
                child: Icon(
                  Icons.account_circle,
                  size: MediaQuery.of(context).size.width * 0.16,
                ),
              ),
              ElevatedButton(
                child: Container(
                  child: Text(
                    'Sign In / Sign Up',
                    style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.045),
                  ),
                ),
                onPressed: () => pushToRoute(
                  context: context,
                  title: 'Sign In / Sign Up',
                  fullScreenDialog: true,
                  view: LoginOrRegisterView(updateView: updateUser),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
