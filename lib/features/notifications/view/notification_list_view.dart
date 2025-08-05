import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart'
    show QuerySnapshot, QueryDocumentSnapshot;
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_template/core/mixins/firebase_user_mixin.dart';
import 'package:flutter_template/core/views/error/default_error_view.dart';
import 'package:flutter_template/core/views/error/sign_in_required_view.dart';
import 'package:flutter_template/core/views/error/something_went_wrong_view.dart';
import 'package:flutter_template/features/notifications/data/notification_helper.dart';
import 'package:flutter_template/features/notifications/models/notification_item_model.dart';
import 'package:flutter_template/features/notifications/view/notification_item.dart';

class NotificationView extends StatefulWidget {
  @override
  _NotificationViewState createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView>
    with FirebaseUserStatefulMixin {
  Stream<QuerySnapshot>? _fetchUserNotificationsFromFirestore;

  @override
  void updateUser() {
    super.updateUser();
    setState(() => _fetchUserNotificationsFromFirestore = NotificationHelper
        .shared
        .fetchUserNotificationsFromFirestore(limit: 10));
  }

  @override
  void initState() {
    super.initState();
    _fetchUserNotificationsFromFirestore = NotificationHelper.shared
        .fetchUserNotificationsFromFirestore(limit: 10);
  }

  @override
  Widget build(BuildContext context) {
    return user == null
        ? _UserNotSignedInView(updateUser)
        : StreamBuilder<QuerySnapshot>(
            stream: _fetchUserNotificationsFromFirestore,
            builder: (context, snapshot) {
              switch (snapshot.connectionState) {
                case ConnectionState.active:
                  if (snapshot.hasError)
                    return SomethingWentWrongView();
                  else if (snapshot.hasData) {
                    final List<QueryDocumentSnapshot> _notifications =
                        snapshot.data!.docs;

                    _notifications.removeWhere((snapshot) =>
                        !(snapshot.data() as Map<String, dynamic>).containsKey(
                            NotificationItemModel.NOTIFICATION_CREATED_AT));

                    return _notifications.isEmpty
                        ? _NoNotificationsView()
                        : _NotificationListView(_notifications);
                  } else
                    return _NoNotificationsView();
                case ConnectionState.done:
                  return _UserNotSignedInView(updateUser);
                default:
                  return _LoadingNotificationListView();
              }
            },
          );
  }
}

class _NoNotificationsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DefaultErrorView(
      iconData: Icons.notifications_off,
      message: 'You Currently Have No Notifications Right Now',
    );
  }
}

class _UserNotSignedInView extends StatelessWidget {
  final VoidCallback updateUser;

  _UserNotSignedInView(this.updateUser);

  @override
  Widget build(BuildContext context) {
    return SignInRequiredView(
      message: 'Please Sign In To View Your Notifications',
      updateUser: updateUser,
    );
  }
}

class _LoadingNotificationListView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [1, 2, 3, 4, 5, 6]
          .map(
            (_) => Container(
              padding: EdgeInsets.all(10),
              height: 70,
              child: Shimmer.fromColors(
                baseColor: Colors.grey,
                highlightColor: Colors.white,
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications,
                      size: 35,
                      color: Theme.of(context).primaryColor,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 8.0,
                            color: Colors.white,
                          ),
                          Container(
                            width: double.infinity,
                            height: 8.0,
                            color: Colors.white,
                          ),
                          Container(
                            width: 40.0,
                            height: 8.0,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _NotificationListView extends StatefulWidget {
  final List<QueryDocumentSnapshot> notifications;

  _NotificationListView(this.notifications);

  @override
  __NotificationListViewState createState() => __NotificationListViewState();
}

class __NotificationListViewState extends State<_NotificationListView> {
  final ScrollController _scrollController = ScrollController();
  List<QueryDocumentSnapshot> _notifications = [];
  bool _hasMore = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _notifications = widget.notifications;
    _scrollController.addListener(() {
      double maxScroll = _scrollController.position.maxScrollExtent;
      double currentScroll = _scrollController.position.pixels;
      double delta = MediaQuery.of(context).size.height * 0.20;
      if (maxScroll - currentScroll <= delta) {
        _getMoreNotificationsFromFirestore();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.dispose();
  }

  Future<void> _getMoreNotificationsFromFirestore() async {
    if (_isLoading) return;

    if (!_hasMore) return;

    setState(() => _isLoading = true);

    final QuerySnapshot _snapshot = await NotificationHelper.shared
        .getUserNotificationsFromFirestore(lastDocument: _notifications.last);

    if (_snapshot.docs.isEmpty) {
      setState(() {
        _hasMore = false;
        return;
      });
    }
    setState(() {
      _notifications += _snapshot.docs;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      child: ListView(
        controller: _scrollController,
        children: _notifications
            .map((notification) => NotificationItem(
                notificationItem:
                    NotificationItemModel.fromSnapshot(notification)))
            .toList(),
      ),
    );
  }
}
