import 'package:flutter/foundation.dart';

/// Where the Laravel API is.
///
/// Set it with `--dart-define=API_BASE_URL=http://<host>:8000`. Without it,
/// the app uses the developer's machine as seen from the emulator or
/// simulator: `10.0.2.2` on Android and `localhost` on iOS.
class ApiConfig {
  const ApiConfig._();

  static const String _fromDefine = String.fromEnvironment('API_BASE_URL');

  static const String androidDefault = 'http://10.0.2.2:8000';
  static const String iosDefault = 'http://localhost:8000';

  static String get baseUrl =>
      resolveBaseUrl(fromDefine: _fromDefine, platform: defaultTargetPlatform);

  @visibleForTesting
  static String resolveBaseUrl({
    required String fromDefine,
    required TargetPlatform platform,
  }) {
    final value = fromDefine.trim();
    if (value.isNotEmpty) {
      return value.endsWith('/') ? value.substring(0, value.length - 1) : value;
    }
    return platform == TargetPlatform.android ? androidDefault : iosDefault;
  }
}
