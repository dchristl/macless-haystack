import 'package:macless_haystack/findMy/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('identifies encrypted reports until they are decoded', () {
    final report = FindMyLocationReport.decrypted(
      {'payload': 'encrypted-payload'},
      'private-key',
      'report-id',
    );

    expect(report.isEncrypted(), isTrue);
    expect(report.getId(), 'report-id');
  });

  test('keeps coordinates within the supported range unchanged', () {
    final report = FindMyLocationReport.withHash(
      0,
      0,
      DateTime.utc(2025),
      'report-hash',
    );

    expect(report.correctCoordinate(90, 90), 90);
    expect(report.correctCoordinate(-180, 180), -180);
    expect(report.correctCoordinate(12.5, 90), 12.5);
  });
}
