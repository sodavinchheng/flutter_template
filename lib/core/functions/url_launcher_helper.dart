import 'package:flutter/material.dart' show BuildContext, Theme, TargetPlatform;
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_template/core/functions/enum_helper.dart';
import 'package:flutter_template/core/widgets/alert_dialog_helper.dart';

enum UrlTypes {
  http,
  https,
  tel,
  sms,
  email,
}

String _paramsToString(Map<String, String> params) {
  String _result = '';
  params.forEach(
      (key, value) => _result += '$key=${value.replaceAll(' ', '%20')}');

  return _result;
}

Future<bool> launchUrl({
  required BuildContext context,
  required UrlTypes type,
  required String value,
  Map<String, String>? params,
}) async {
  final String _prefix = getEnumRawValue(type);
  final String _url = params == null
      ? '$_prefix:$value'
      : Theme.of(context).platform == TargetPlatform.iOS
          ? '$_prefix:$value&${_paramsToString(params)}'
          : '$_prefix:$value?${_paramsToString(params)}';

  bool _hasLaunched = false;

  if (await canLaunch(_url))
    _hasLaunched = await launch(_url);
  else
    showAlertDialog(
      context: context,
      title: 'Something Went Wrong',
      message:
          'We Are Unable To Make Your Request Right Now. Please Try Again Later',
      dismissText: 'Okay',
    );

  return _hasLaunched;
}
