import 'package:flutter_test/flutter_test.dart';
import 'package:macless_haystack/demo/demo_data.dart';

void main() {
  test('demo fixture contains varied US accessories and history', () {
    expect(DemoData.specs, hasLength(4));
    expect(DemoData.specs.where((spec) => !spec.isActive), hasLength(1));
    expect(
      DemoData.specs.every(
        (spec) =>
            DemoData.historyFor(spec).length >= 10 &&
            spec.lastLocation.latitude.abs() <= 90,
      ),
      isTrue,
    );
    expect(
      DemoData.specs.every(
        (spec) => spec.lastLocation.longitude.abs() <= 180,
      ),
      isTrue,
    );
    expect(
      DemoData.specs.map((spec) => spec.lastLocation.longitude).every(
            (longitude) => longitude < -70,
          ),
      isTrue,
    );
  });
}
