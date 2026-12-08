import 'package:flutter_test/flutter_test.dart';
import 'package:melon_mobile/config/stem_config.dart';

void main() {
  test('dev config has API and Cognito ids', () {
    expect(StemConfig.dev.apiUrl, contains('execute-api'));
    expect(StemConfig.dev.userPoolId, isNotEmpty);
    expect(StemConfig.dev.userPoolClientId, isNotEmpty);
  });
}
