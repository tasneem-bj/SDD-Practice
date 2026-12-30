import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/config/api_config.dart';

void main() {
  test('Android defaults to the host machine as 10.0.2.2', () {
    expect(
      ApiConfig.resolveBaseUrl(
        fromDefine: '',
        platform: TargetPlatform.android,
      ),
      'http://10.0.2.2:8000',
    );
  });

  test('iOS defaults to localhost', () {
    expect(
      ApiConfig.resolveBaseUrl(fromDefine: '', platform: TargetPlatform.iOS),
      'http://localhost:8000',
    );
  });

  test('API_BASE_URL wins, without a trailing slash', () {
    expect(
      ApiConfig.resolveBaseUrl(
        fromDefine: 'http://192.168.1.20:8000/',
        platform: TargetPlatform.android,
      ),
      'http://192.168.1.20:8000',
    );
  });
}
