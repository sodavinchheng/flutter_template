import 'package:flutter/material.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';
import 'package:flutter_template/core/widgets/ink_well_helper.dart';
import 'package:flutter_template/features/notifications/data/notification_helper.dart';
import 'package:flutter_template/features/notifications/models/notification_item_model.dart';

class NotificationItem extends StatefulWidget {
  final NotificationItemModel notificationItem;

  NotificationItem({required this.notificationItem});

  @override
  _NotificationItemState createState() => _NotificationItemState();
}

class _NotificationItemState extends State<NotificationItem> {
  bool _isSeen = false;

  @override
  void initState() {
    super.initState();
    _isSeen = widget.notificationItem.isSeen;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: createInkWell(
        onTap: () {
          if (!widget.notificationItem.isSeen) {
            NotificationHelper.shared.updateIsSeen(widget.notificationItem.id);

            setState(() => _isSeen = true);
          }

          showAlertDialog(
            context: context,
            title: widget.notificationItem.title,
            message: widget.notificationItem.body,
          );
        },
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Colors.grey,
                style: BorderStyle.solid,
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              _isSeen
                  ? SizedBox()
                  : Container(
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: SizedBox(
                        width: 10,
                        height: 10,
                      ),
                    ),
              Icon(
                Icons.notifications,
                size: 35,
                color: Theme.of(context).primaryColor,
              ),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.notificationItem.title,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        widget.notificationItem.body,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            widget.notificationItem.createdAt
                                .toDate()
                                .toString()
                                .split(' ')[0],
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
