import 'package:flutter/material.dart';
import 'package:flutter_template/core/constants/app.dart';
import 'package:flutter_template/core/firebase/firebase_cloud_messaging_helper.dart';
import 'package:flutter_template/core/functions/navigation_route_helper.dart';
import 'package:flutter_template/core/functions/token_helper.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/card_helper.dart';
import 'package:flutter_template/core/widgets/ink_well_helper.dart';
import 'package:flutter_template/core/widgets/switch_helper.dart';
import 'package:flutter_template/core/views/web_view/web_view_with_loading_indicator.dart';

class UserSettings extends StatefulWidget {
  @override
  _UserSettingsState createState() => _UserSettingsState();
}

class _UserSettingsState extends State<UserSettings> {
  bool _receivingNotifications = true;

  @override
  void initState() {
    super.initState();
    FirebaseCloudMessagingHelper.shared
        .isNotificationsEnabled()
        .then((enabled) => setState(() => _receivingNotifications = enabled));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: TokenHelper.shared.getAccessToken(),
      builder: (context, snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.done:
            if (snapshot.hasError)
              return _DefaultUserSettingsView(_receivingNotifications);
            else if (snapshot.hasData)
              return _UserSignedInSettingsView(_receivingNotifications);
            else
              return _DefaultUserSettingsView(_receivingNotifications);
          default:
            return _DefaultUserSettingsView(_receivingNotifications);
        }
      },
    );
  }
}

class _UserSettingsItem extends StatelessWidget {
  final int index;
  final String settingName;
  final String? description;
  final bool pushRoute;
  final Widget? route;
  final bool receivingNotifications;

  _UserSettingsItem({
    required this.index,
    required this.settingName,
    this.description,
    required this.pushRoute,
    this.route,
    required this.receivingNotifications,
  });

  @override
  Widget build(BuildContext context) {
    return createInkWell(
      onTap: pushRoute
          ? () => pushToRoute(
                context: context,
                title: settingName,
                fullScreenDialog: false,
                view: route ?? SizedBox(),
              )
          : null,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
        decoration: BoxDecoration(
          border: index == 0
              ? null
              : Border(
                  top: BorderSide(
                    color: Colors.grey,
                    style: BorderStyle.solid,
                    width: 0.5,
                  ),
                ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settingName,
                  style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.045),
                ),
                description != null
                    ? Text(
                        description!,
                        style: TextStyle(
                          fontSize: MediaQuery.of(context).size.width * 0.035,
                          color: Colors.grey.shade500,
                        ),
                      )
                    : SizedBox(),
              ],
            ),
            SizedBox(width: 10),
            pushRoute
                ? Icon(Icons.arrow_forward_ios)
                : createSwitch(
                    context: context,
                    value: receivingNotifications,
                    onChanged: (value) {
                      showAlertDialog(
                        context: context,
                        title: receivingNotifications
                            ? 'Notifications Enabled'
                            : 'Notifications Disabled',
                        message: receivingNotifications
                            ? 'To Disable Push Notifications, Please Go To Settings & Turn Notifications Off For Flutter Template App'
                            : 'To Receive Push Notifications, Please Go To Settings & Turn Notifications On For Flutter Template App',
                        dismissText: 'Okay',
                      );
                    },
                  )
          ],
        ),
      ),
    );
  }
}

class _DefaultUserSettingsView extends StatelessWidget {
  final bool receivingNotifications;

  _DefaultUserSettingsView(this.receivingNotifications);

  @override
  Widget build(BuildContext context) {
    return createCard(
      padding: EdgeInsets.symmetric(horizontal: 5),
      view: Column(
        children: [
          _UserSettingsItem(
            index: 0,
            settingName: 'Notifications',
            description: receivingNotifications
                ? 'Receving Push Notifications'
                : 'Notifications Disabled',
            pushRoute: false,
            receivingNotifications: receivingNotifications,
          ),
          _UserSettingsItem(
            index: 1,
            settingName: 'User Manual',
            pushRoute: true,
            route: WebViewWithLoadingIndicator(url: AppConstants.userManualURL),
            receivingNotifications: receivingNotifications,
          ),
        ],
      ),
    );
  }
}

class _UserSignedInSettingsView extends StatelessWidget {
  final bool receivingNotifications;

  _UserSignedInSettingsView(this.receivingNotifications);

  @override
  Widget build(BuildContext context) {
    return createCard(
      padding: EdgeInsets.symmetric(horizontal: 5),
      view: Column(
        children: [
          _UserSettingsItem(
            index: 0,
            settingName: 'Notifications',
            description: receivingNotifications
                ? 'Receving Push Notifications'
                : 'Notifications Disabled',
            pushRoute: false,
            receivingNotifications: receivingNotifications,
          ),
          _UserSettingsItem(
            index: 2,
            settingName: 'User Manual',
            pushRoute: true,
            route: WebViewWithLoadingIndicator(url: AppConstants.userManualURL),
            receivingNotifications: receivingNotifications,
          ),
        ],
      ),
    );
  }
}
