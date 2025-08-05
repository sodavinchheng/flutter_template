import 'package:flutter/material.dart';
import 'package:flutter_template/core/functions/keyboard_helper.dart';
import 'package:flutter_template/features/auth/view/auth/form/register_form.dart';
import 'package:flutter_template/features/auth/view/auth/form/login_form.dart';

class LoginOrRegisterView extends StatefulWidget {
  final VoidCallback updateView;

  LoginOrRegisterView({required this.updateView});

  @override
  _LoginOrRegisterViewState createState() => _LoginOrRegisterViewState();
}

class _LoginOrRegisterViewState extends State<LoginOrRegisterView>
    with TickerProviderStateMixin {
  TabController? _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(vsync: this, length: 2);
    _tabController?.addListener(() => dismissKeyboard(context));
  }

  @override
  void dispose() {
    super.dispose();
    _tabController?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: GestureDetector(
        onTap: () => dismissKeyboard(context),
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              labelColor: Colors.black,
              indicatorColor: Theme.of(context).primaryColor,
              tabs: [
                Tab(
                  child: Center(child: Text('Login')),
                ),
                Tab(
                  child: Center(child: Text('Register')),
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  Center(
                    child: SingleChildScrollView(
                      child: LoginForm(
                        tabController: _tabController!,
                        updateView: widget.updateView,
                      ),
                    ),
                  ),
                  Center(
                    child: SingleChildScrollView(
                      child: RegisterForm(
                        tabController: _tabController!,
                        updateView: widget.updateView,
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
