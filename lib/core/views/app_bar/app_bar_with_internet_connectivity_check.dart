import 'package:connectivity/connectivity.dart' show ConnectivityResult;
import 'package:flutter/material.dart';
import 'package:flutter_template/core/helpers/internet_connectivity_helper.dart';
import 'package:flutter_template/core/helpers/socket_helper.dart';

class AppBarWithInternetConnectivityCheck extends StatefulWidget {
  final String title;

  AppBarWithInternetConnectivityCheck({required this.title});

  @override
  _AppBarWithInternetConnectivityCheckState createState() =>
      _AppBarWithInternetConnectivityCheckState();
}

class _AppBarWithInternetConnectivityCheckState
    extends State<AppBarWithInternetConnectivityCheck> {
  bool _isConnectedToInternet = true;
  bool _isSocketConnected = true;

  void _onSocketConnected(data) {
    print('***Connected***');
    if (mounted) setState(() => _isSocketConnected = true);
  }

  void _onSocketConnectError(data) => print('***Not Connected***');

  void _onSocketDisconnected(data) {
    print('***Disconnected***');
    if (mounted) setState(() => _isSocketConnected = false);
  }

  void _onConnectivityChanged(ConnectivityResult result) {
    SocketHelper.shared.disconnectSocket();
    switch (result) {
      case ConnectivityResult.none:
        if (mounted) setState(() => _isConnectedToInternet = false);
        break;
      default:
        SocketHelper.shared.connectSocket();
        if (mounted)
          setState(() {
            _isConnectedToInternet = true;
            _isSocketConnected = SocketHelper.shared.isSocketConnected();
          });
        break;
    }
  }

  @override
  void initState() {
    super.initState();
    if (mounted) {
      InternetConnectivityHelper.shared.initConnectivity().then((result) {
        if (mounted)
          setState(() {
            _isConnectedToInternet = result != ConnectivityResult.none;
            _isSocketConnected = SocketHelper.shared.isSocketConnected();
          });
      });
      InternetConnectivityHelper.shared.listenToConnectivityChanges(
          onConnectivityChanged: _onConnectivityChanged);

      SocketHelper.shared.setSocketListener(
        onConnect: _onSocketConnected,
        onConnectError: _onSocketConnectError,
        onDisconnect: _onSocketDisconnected,
      );
    }
  }

  @override
  void dispose() {
    super.dispose();
    InternetConnectivityHelper.shared.stopListeningToConnectivityChanges();
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      toolbarHeight: 100,
      title: _isConnectedToInternet
          ? _isSocketConnected
              ? Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width *
                        0.05 /
                        MediaQuery.of(context).textScaleFactor,
                  ),
                )
              : Column(
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width *
                            0.05 /
                            MediaQuery.of(context).textScaleFactor,
                      ),
                    ),
                    Text(
                      'Not Connected To Tokyo Network',
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width *
                            0.035 /
                            MediaQuery.of(context).textScaleFactor,
                      ),
                    ),
                  ],
                )
          : Column(
              children: [
                Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width *
                        0.05 /
                        MediaQuery.of(context).textScaleFactor,
                  ),
                ),
                Text(
                  'Not Connected To Internet',
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.width *
                        0.035 /
                        MediaQuery.of(context).textScaleFactor,
                  ),
                ),
              ],
            ),
      backgroundColor: _isConnectedToInternet
          ? _isSocketConnected
              ? Theme.of(context).primaryColor
              : Colors.yellow.shade800
          : Colors.red,
    );
  }
}
