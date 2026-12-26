import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../data/core/app_config.dart';
import '../data/core/socket_client.dart';
import '../di/git_it.dart';
import 'cubits/socket_listener/socket_listener_cubit.dart';
import 'cubits/user_connection/user_connection_cubit.dart';

/// Opens the live connection after sign-in and keeps it alive when the
/// network comes back.
class Session {
  Session._();

  static StreamSubscription<List<ConnectivityResult>>? _net;
  static bool _running = false;

  static void start() {
    if (_running) return;
    _running = true;
    _connect();
    if (!AppConfig.useMockApi) {
      _net = Connectivity().onConnectivityChanged.listen((results) {
        final online = results.any((r) => r != ConnectivityResult.none);
        if (online) {
          _connect();
        } else {
          getItInstance<SocketClient>().closeConnection();
        }
      });
    }
  }

  static void _connect() {
    final listener = getItInstance<SocketListenerCubit>();
    getItInstance<SocketClient>()
        .startListening(onDataReceived: listener.receiveEventFromServer);
    getItInstance<UserConnectionCubit>().connection();
  }

  static void stop() {
    _running = false;
    _net?.cancel();
    _net = null;
    getItInstance<SocketClient>().closeConnection();
  }
}
