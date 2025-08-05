import 'package:flutter/material.dart';

class DefaultErrorView extends StatelessWidget {
  final String message;
  final IconData? iconData;
  final Widget? button;

  DefaultErrorView({
    required this.message,
    this.iconData,
    this.button,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              iconData ?? Icons.error,
              size: 70,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(height: 10),
            Text(
              message,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            button ?? SizedBox(),
          ],
        ),
      ),
    );
  }
}
