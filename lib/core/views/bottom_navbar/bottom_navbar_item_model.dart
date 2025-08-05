import 'package:flutter/material.dart' show Widget, Icon, Icons;
import 'package:flutter_template/features/auth/view/user_profile/user_account_view.dart';
import 'package:flutter_template/features/notifications/data/notification_helper.dart';
import 'package:flutter_template/features/notifications/view/notification_list_view.dart';
import 'package:flutter_template/features/offline_map/view/offline_map_view.dart';

class BottomNavbarItemModel {
  final String title;
  final String label;
  final Widget icon;
  final Widget view;

  BottomNavbarItemModel({
    required this.title,
    required this.label,
    required this.icon,
    required this.view,
  });
}

List<BottomNavbarItemModel> getBottomNavbarViews() {
  return [
    BottomNavbarItemModel(
      title: 'Account',
      label: 'Account',
      icon: Icon(Icons.account_circle),
      view: UserAccountView(),
    ),
    BottomNavbarItemModel(
      title: 'Offline Map',
      label: 'Map',
      icon: Icon(Icons.location_on),
      view: OfflineMapView(),
    ),
    BottomNavbarItemModel(
      title: 'Notification',
      label: 'Notification',
      icon: NotificationHelper.shared.getNotificationBottomNavBarIcon(),
      view: NotificationView(),
    ),
  ];
}
