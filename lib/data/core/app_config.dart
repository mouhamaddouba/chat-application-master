/// Build-time switches. Pass them with `--dart-define`:
///
/// * `USE_MOCK_API=false` talks to a real server instead of the in-app demo
///   server (default: true, so the app runs with no backend at all).
/// * `API_BASE_URL=...` the REST base, e.g.
///   `http://10.0.2.2:8080/server/web/index.php` for the bundled Dart server.
/// * `SOCKET_URL=...` the WebSocket address, e.g. `ws://10.0.2.2:8080/ws`.
/// * `MOCK_LIVELY=false` stops the demo colleagues from writing on their own.
class AppConfig {
  AppConfig._();

  static const bool useMockApi =
      bool.fromEnvironment('USE_MOCK_API', defaultValue: true);

  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL',
      defaultValue: 'https://smagroup.gyoumu.cloud/server/web/index.php');

  static const String socketUrl = String.fromEnvironment('SOCKET_URL',
      defaultValue: 'wss://smagroup.gyoumu.cloud/ws');

  static const bool mockLively =
      bool.fromEnvironment('MOCK_LIVELY', defaultValue: true);

  /// Demo account of the in-app server.
  static const String demoEmail = 'demo@telework.app';
  static const String demoPassword = '12345678';
}
