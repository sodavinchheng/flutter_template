import 'package:cloud_firestore/cloud_firestore.dart'
    show CollectionReference, Query, QuerySnapshot, QueryDocumentSnapshot;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/firebase/firebase_auth_helper.dart';
import 'package:flutter_template/core/firebase/firestore_helper.dart';
import 'package:flutter_template/features/notifications/models/notification_item_model.dart';

class NotificationHelper {
  static final NotificationHelper shared = NotificationHelper();

  Stream<QuerySnapshot> fetchUserNotificationsFromFirestore({int? limit}) {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return Stream.empty();

    final CollectionReference _reference = FirestoreHelper.shared
        .getCollectionReference(path: FirestoreCollectionPaths.notifications);
    final Query _query = limit == null
        ? _reference.orderBy(NotificationItemModel.NOTIFICATION_CREATED_AT,
            descending: true)
        : _reference
            .orderBy(NotificationItemModel.NOTIFICATION_CREATED_AT,
                descending: true)
            .limit(limit);

    return _query.snapshots();
  }

  Future<QuerySnapshot> getUserNotificationsFromFirestore(
      {QueryDocumentSnapshot? lastDocument}) {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return Future.value();

    final CollectionReference _reference = FirestoreHelper.shared
        .getCollectionReference(path: FirestoreCollectionPaths.notifications);
    final Query _query = lastDocument == null
        ? _reference
            .orderBy(NotificationItemModel.NOTIFICATION_CREATED_AT,
                descending: true)
            .limit(10)
        : _reference
            .orderBy(NotificationItemModel.NOTIFICATION_CREATED_AT,
                descending: true)
            .limit(10)
            .startAfterDocument(lastDocument);

    return _query.get();
  }

  Future<void> updateIsSeen(String notificationId) async {
    if (!FirebaseAuthHelper.shared.isUserSignedIn()) return;

    await FirestoreHelper.shared.updateDocumentField(
      path: FirestoreCollectionPaths.notifications,
      docName: notificationId,
      fieldName: NotificationItemModel.NOTIFICATION_IS_SEEN,
      newValue: true,
    );
  }

  Widget getNotificationBottomNavBarIcon() {
    return StreamBuilder<QuerySnapshot>(
      stream: fetchUserNotificationsFromFirestore(),
      builder: (context, snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.active:
            if (snapshot.hasError)
              return Icon(Icons.notifications);
            else if (snapshot.hasData) {
              final List<QueryDocumentSnapshot> _notifications =
                  snapshot.data!.docs;
              bool _showBadge = false;
              int _notSeenCount = 0;

              _notifications.forEach((notification) {
                bool _isSeen = (notification.data() as Map<String, dynamic>)[
                        NotificationItemModel.NOTIFICATION_IS_SEEN] ??
                    false;
                if (!_isSeen) {
                  _showBadge = true;
                  _notSeenCount += 1;
                }
              });

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(Icons.notifications),
                  _showBadge
                      ? Positioned(
                          right: -3,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: Text(
                                _notSeenCount.toString(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        )
                      : SizedBox()
                ],
              );
            } else
              return Icon(Icons.notifications);
          default:
            return Icon(Icons.notifications);
        }
      },
    );
  }
}
