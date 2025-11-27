import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import './auth_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend/utils/env_key.dart';

final websocketServiceProvider = Provider((ref) => WebsocketService(ref));

class WebsocketService {
  final Ref _ref;
  IO.Socket? _socket;
  final String _websocketUrl = dotenv.env[EnvKey.backendUrl.value]!;

  WebsocketService(this._ref);

  void connect() {
    if (_socket != null && _socket!.connected) {
      return;
    }

    final accessToken = _ref.read(supabaseProvider).auth.currentSession?.accessToken;

    _socket = IO.io(
      _websocketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableForceNew()
          .disableAutoConnect()
          .setExtraHeaders({
            if (accessToken != null) 'Authorization': 'Bearer $accessToken',
          })
          .build(),
    );

    _socket?.connect();

    _socket?.onConnect((_) {
      print('WebSocket connected');
    });

    _socket?.onDisconnect((_) {
      print('WebSocket disconnected');
    });

    _socket?.onConnectError((error) {
      print('WebSocket connection error: $error');
    });

    _socket?.onError((error) {
      print('WebSocket error: $error');
    });
  }

  void disconnect() {
    _socket?.disconnect();
  }

  void listen(String event, Function(dynamic) callback) {
    _socket?.on(event, callback);
  }

  void emit(String event, dynamic data) {
    _socket?.emit(event, data);
  }
}
