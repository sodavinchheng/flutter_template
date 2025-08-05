import 'dart:async' show StreamSubscription;

import 'package:connectivity/connectivity.dart';
import 'package:flutter/material.dart' show VoidCallback;
import 'package:flutter/services.dart' show PlatformException;

class InternetConnectivityHelper {
  static final InternetConnectivityHelper shared = InternetConnectivityHelper();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _subscription;

  Future<ConnectivityResult> initConnectivity() async {
    ConnectivityResult _result = ConnectivityResult.none;

    try {
      _result = await _connectivity.checkConnectivity();
    } on PlatformException catch (error) {
      print(error.toString());
    }

    return _result;
  }

  void listenToConnectivityChanges({
    required void Function(ConnectivityResult) onConnectivityChanged,
    VoidCallback? onDone,
    Function? onError,
    bool? cancelOnError,
  }) {
    _subscription = _connectivity.onConnectivityChanged.listen(
      onConnectivityChanged,
      onDone: onDone,
      onError: onError,
      cancelOnError: cancelOnError,
    );
  }

  void stopListeningToConnectivityChanges() => _subscription?.cancel();
}
