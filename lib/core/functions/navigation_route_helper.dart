import 'package:flutter/material.dart';
import 'package:flutter_template/core/views/app_bar/app_bar_with_internet_connectivity_check.dart';

Widget _createRouteViewWithScaffold({
  required BuildContext context,
  required String title,
  required Widget view,
}) =>
    Scaffold(
      appBar: PreferredSize(
        preferredSize:
            Size.fromHeight(MediaQuery.of(context).size.height * 0.07),
        child: AppBarWithInternetConnectivityCheck(title: title),
      ),
      body: view,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    );

MaterialPageRoute _createRouteWithScaffold({
  required BuildContext context,
  required String title,
  required bool fullScreenDialog,
  required Widget view,
}) =>
    MaterialPageRoute(
      fullscreenDialog: fullScreenDialog,
      builder: (context) => _createRouteViewWithScaffold(
        context: context,
        title: title,
        view: view,
      ),
    );

void pushToRoute({
  required BuildContext context,
  required String title,
  required bool fullScreenDialog,
  required Widget view,
}) =>
    Navigator.of(context).push(
      _createRouteWithScaffold(
        context: context,
        title: title,
        fullScreenDialog: fullScreenDialog,
        view: view,
      ),
    );

void popToFirstRoute(BuildContext context) =>
    Navigator.of(context).popUntil((route) => route.isFirst);
