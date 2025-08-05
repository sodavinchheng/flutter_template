import 'package:flutter/cupertino.dart' show CupertinoSwitch;
import 'package:flutter/material.dart' show BuildContext, Theme, TargetPlatform, Widget, Switch;

Widget createSwitch({
  required BuildContext context,
  required bool value,
  required void Function(bool) onChanged,
}) {
  return Theme.of(context).platform == TargetPlatform.iOS
      ? CupertinoSwitch(value: value, onChanged: onChanged)
      : Switch(value: value, onChanged: onChanged);
}
