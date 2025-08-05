import 'package:socket_io_client/socket_io_client.dart';
import 'package:flutter_template/core/constants/socket.dart';

class SocketHelper {
  static const String SOCKET_EVENT_PAYMENT_CONFIRMED = 'payment-confirmed';
  static const String SOCKET_EVENT_PAYMENT_CONFIRMED_VENDOR = 'vendor';

  static final SocketHelper shared = SocketHelper();

  Socket? _socket;

  void initSocket() {
    if (_socket == null)
      _socket = io('http://${SocketConstants.socketListenerIP}', <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
      });
  }

  void setSocketListener({
    void Function(dynamic)? onConnect,
    void Function(dynamic)? onConnectError,
    void Function(dynamic)? onDisconnect,
  }) {
    if (onConnect != null) _socket?.onConnect(onConnect);
    if (onConnectError != null) _socket?.onConnectError(onConnectError);
    if (onDisconnect != null) _socket?.onDisconnect(onDisconnect);
  }

  bool isSocketConnected() => _socket?.connected ?? false;

  void connectSocket() => _socket?.connect();

  void disconnectSocket() => _socket?.disconnect();

  void sendData(String event, Map<String, dynamic> data) => _socket?.emit(event, data);
}
