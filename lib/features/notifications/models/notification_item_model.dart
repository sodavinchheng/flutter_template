import 'package:cloud_firestore/cloud_firestore.dart'
    show QueryDocumentSnapshot, Timestamp;

class NotificationItemModel {
  static const String NOTIFICATION_TITLE = 'title';
  static const String NOTIFICATION_BODY = 'body';
  static const String NOTIFICATION_CREATED_AT = 'createdAt';
  static const String NOTIFICATION_IS_SEEN = 'isSeen';

  final String id;
  final String title;
  final String body;
  final Timestamp createdAt;
  final bool isSeen;

  NotificationItemModel.fromSnapshot(QueryDocumentSnapshot snapshot)
      : this.id = snapshot.id,
        this.title =
            (snapshot.data() as Map<String, dynamic>)[NOTIFICATION_TITLE] ?? '',
        this.body =
            (snapshot.data() as Map<String, dynamic>)[NOTIFICATION_BODY] ?? '',
        this.createdAt = (snapshot.data()
                as Map<String, dynamic>)[NOTIFICATION_CREATED_AT] ??
            Timestamp.now(),
        this.isSeen =
            (snapshot.data() as Map<String, dynamic>)[NOTIFICATION_IS_SEEN] ??
                false;
}
