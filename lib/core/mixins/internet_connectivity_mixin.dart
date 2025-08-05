import 'package:connectivity/connectivity.dart' show ConnectivityResult;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/helpers/internet_connectivity_helper.dart';
import 'package:flutter_template/core/helpers/socket_helper.dart';

mixin InternetConnectivityMixin<T extends StatefulWidget> on State<T> {
  void _onSocketConnected(data) {
    if (mounted) setState(() {});
  }

  void _onConnectivityChanged(ConnectivityResult result) {
    if (result != ConnectivityResult.none &&
        SocketHelper.shared.isSocketConnected()) if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    InternetConnectivityHelper.shared.listenToConnectivityChanges(
        onConnectivityChanged: _onConnectivityChanged);

    SocketHelper.shared.setSocketListener(onConnect: _onSocketConnected);
  }

  @override
  void dispose() {
    super.dispose();
    InternetConnectivityHelper.shared.stopListeningToConnectivityChanges();
  }
}
