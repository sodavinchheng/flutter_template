import 'dart:convert' show jsonDecode;

import 'package:flutter/services.dart' show rootBundle;

Future<List<dynamic>> readJsonFromAssets(String assetName) async {
  final String _json = await rootBundle.loadString(assetName);
  final _data = await jsonDecode(_json);

  return _data;
}