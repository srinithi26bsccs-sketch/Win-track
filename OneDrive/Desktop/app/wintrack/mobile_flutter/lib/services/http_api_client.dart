import 'api_client.dart';
import 'http_api_client_stub.dart'
    if (dart.library.io) 'http_api_client_io.dart';

/// Creates an [ApiClient] targeting the WinTrack Node.js API.
///
/// Uses `http://10.0.2.2:4000` by default on Android emulators (override via
/// `--dart-define=WINTRACK_API_URL=http://localhost:4000`).
ApiClient createHttpApiClient({String? baseUrl}) {
  const configured = String.fromEnvironment(
    'WINTRACK_API_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );
  return createPlatformHttpApiClient(baseUrl ?? configured);
}
