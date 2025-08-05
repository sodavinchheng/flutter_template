import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/firebase/firebase_cloud_messaging_helper.dart';
import 'package:flutter_template/core/functions/google_api_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/functions/token_helper.dart';
import 'package:flutter_template/core/helpers/device_info_helper.dart';
import 'package:flutter_template/core/helpers/socket_helper.dart';
import 'package:flutter_template/core/views/app_bar/app_bar_with_internet_connectivity_check.dart';
import 'package:flutter_template/core/views/bottom_navbar/bottom_navbar_controller.dart';
import 'package:flutter_template/core/views/bottom_navbar/bottom_navbar_item_model.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/features/auth/data/user_profile_helper.dart';

class MainViewController extends StatefulWidget {
  @override
  _MainViewControllerState createState() => _MainViewControllerState();
}

void Function(int)? updateMainView;

class _MainViewControllerState extends State<MainViewController>
    with WidgetsBindingObserver {
  int _currentPage = 0;
  List<BottomNavbarItemModel> _bottomNavbarViews = getBottomNavbarViews();

  void _updateView(int index) {
    if (mounted)
      setState(() {
        _currentPage = index;
        _bottomNavbarViews = getBottomNavbarViews();
      });
  }

  void _updateViewNavBar(int index) {
    if (_currentPage == index) return;

    _updateView(index);
  }

  void _onUserSignedIn(User user) {
    UserProfileHelper.shared.initialUpdateUserProfile(user);
    Future.delayed(Duration(microseconds: 1)).then(
        (value) => DeviceInfoHelper.shared.saveDeviceInfoToFirestore(context));
  }

  void _onUserSignedOut() {
    TokenHelper.shared.clearClientToken();
    TokenHelper.shared.clearAccessToken();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    updateMainView = (index) {
      _updateView(index);
      popToFirstRoute(context);
    };

    SocketHelper.shared.initSocket();

    FirebaseAuthHelper.shared.setUpFirebaseAuth(
      onUserSignedIn: _onUserSignedIn,
      onUserSignedOut: _onUserSignedOut,
    );

    Future.delayed(Duration(microseconds: 1)).then(
      (value) => isGoogleApiAvailable(context).then((available) {
        if (available)
          FirebaseCloudMessagingHelper.shared
              .setUpFirebaseCloudMessaging(context);
        else
          showAlertDialog(
            context: context,
            title: 'Google Play Not Supported Or Disabled',
            message:
                'Google Services Is Not Available On This Device, Or It Is Disabled. Please Enable Google Play Services In Order To Use Features Such As Offline Map, Push Notifications, And Others.',
            dismissText: 'Okay',
          );
      }),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    print('[LifecycleState] $state');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize:
            Size.fromHeight(MediaQuery.of(context).size.height * 0.07),
        child: AppBarWithInternetConnectivityCheck(
            title: _bottomNavbarViews.elementAt(_currentPage).title),
      ),
      body: _bottomNavbarViews.elementAt(_currentPage).view,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      bottomNavigationBar: BottomNavbarController(
        currentPage: _currentPage,
        updateView: _updateViewNavBar,
        bottomNavbarViews: _bottomNavbarViews,
      ),
    );
  }
}
