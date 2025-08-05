import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, showCupertinoDialog;
import 'package:flutter/material.dart';

void showAlertDialog({
  required BuildContext context,
  required String title,
  required String message,
  String dismissText = 'Close',
  VoidCallback? onDismissed,
  List<Widget>? actions,
}) {
  Theme.of(context).platform == TargetPlatform.iOS
      ? showCupertinoDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return CupertinoAlertDialog(
              title: Text(title),
              content: Text(message),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    if (onDismissed != null) onDismissed();
                  },
                  child: Text(
                    dismissText,
                    style:
                        TextStyle(color: actions != null ? Colors.red : null),
                  ),
                ),
                ...?actions,
              ],
            );
          })
      : showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return PopScope(
              onPopInvokedWithResult: (didPop, result) async {
                if (onDismissed != null) onDismissed();
              },
              child: AlertDialog(
                title: Text(title),
                content: Text(message),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      if (onDismissed != null) onDismissed();
                    },
                    child: Text(
                      dismissText,
                      style:
                          TextStyle(color: actions != null ? Colors.red : null),
                    ),
                  ),
                  ...?actions,
                ],
              ),
            );
          },
        );
}

Future<void> showLoadingDialog({
  required BuildContext context,
  required Function asyncFunction,
  String loadingMessage = 'Loading...',
  VoidCallback? onDismissed,
}) async {
  Theme.of(context).platform == TargetPlatform.iOS
      ? showCupertinoDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return CupertinoAlertDialog(
              content: Container(
                child: Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 20),
                      child: CircularProgressIndicator(),
                    ),
                    Container(
                      margin: EdgeInsets.all(10),
                      child: Text(
                        loadingMessage,
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        )
      : showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              content: Container(
                height: 100,
                child: Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 20),
                      child: CircularProgressIndicator(),
                    ),
                    Container(
                      margin: EdgeInsets.all(10),
                      child: Text(
                        loadingMessage,
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
  await asyncFunction();
  Navigator.of(context).pop();
  if (onDismissed != null) onDismissed();
}

Future<void> showPermanentLoadingDialog({
  required BuildContext context,
  String loadingMessage = 'Loading...',
  VoidCallback? onDismissed,
}) async {
  Theme.of(context).platform == TargetPlatform.iOS
      ? showCupertinoDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return CupertinoAlertDialog(
              content: Container(
                child: Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 20),
                      child: CircularProgressIndicator(),
                    ),
                    Container(
                      margin: EdgeInsets.all(10),
                      child: Text(
                        loadingMessage,
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        )
      : showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              content: Container(
                height: 100,
                child: Column(
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 20),
                      child: CircularProgressIndicator(),
                    ),
                    Container(
                      margin: EdgeInsets.all(10),
                      child: Text(
                        loadingMessage,
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
  if (onDismissed != null) onDismissed();
}

void showCustomDialog({
  required BuildContext context,
  required Widget view,
  double? width,
  double? minWidth,
  double? height,
  double? minHeight,
  EdgeInsets? margin,
  EdgeInsets? padding,
  bool barrierDismissible = true,
  bool flexible = false,
  Future<void> Function()? onDismissed,
}) {
  showDialog(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      return PopScope(
        onPopInvokedWithResult: (didPop, result) async {
          if (onDismissed != null) await onDismissed();
        },
        child: Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 10,
          backgroundColor: Colors.white,
          insetPadding: EdgeInsets.zero,
          child: flexible
              ? ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: minWidth ?? 0.0,
                    maxWidth: MediaQuery.of(context).size.width * 0.9,
                    minHeight: minHeight ?? 0.0,
                    maxHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  child: Container(
                    margin: margin ?? EdgeInsets.zero,
                    padding: padding ?? EdgeInsets.only(top: 10),
                    child: view,
                  ),
                )
              : Container(
                  width: width ?? MediaQuery.of(context).size.width * 0.9,
                  height: height ?? MediaQuery.of(context).size.height * 0.5,
                  margin: margin ?? EdgeInsets.zero,
                  padding: padding ?? EdgeInsets.only(top: 10),
                  child: view,
                ),
        ),
      );
    },
  );
}
