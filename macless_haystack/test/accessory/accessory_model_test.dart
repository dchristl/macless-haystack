import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/accessory/accessory_battery.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes and restores an accessory with location and battery state',
      () {
    final original = Accessory(
      id: 'accessory-id',
      name: 'Backpack',
      hashedPublicKey: 'hashed-key',
      datePublished: DateTime(2025, 1, 2, 3, 4, 5),
      color: Colors.blue,
      icon: 'tag',
      isActive: false,
      additionalKeys: ['second-key'],
      hashesWithTS: {'hash': 123},
      lastBatteryStatus: AccessoryBatteryStatus.low,
      locationHistory: [],
    );

    final restored = Accessory.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.name, original.name);
    expect(restored.hashedPublicKey, original.hashedPublicKey);
    expect(restored.datePublished, original.datePublished);
    expect(restored.lastLocation, isNull);
    expect(restored.color.toARGB32(), Colors.blue.toARGB32());
    expect(restored.rawIcon, 'tag');
    expect(restored.isActive, isFalse);
    expect(restored.additionalKeys, ['second-key']);
    expect(restored.hashesWithTS, {'hash': 123});
    expect(restored.lastBatteryStatus, AccessoryBatteryStatus.low);
  });

  test('returns the Unix epoch when no location history exists', () {
    final accessory = Accessory(
      id: 'accessory-id',
      name: 'Empty',
      hashedPublicKey: 'hashed-key',
      datePublished: null,
      additionalKeys: [],
      hashesWithTS: {},
      lastBatteryStatus: null,
      locationHistory: [],
    );

    expect(
        accessory.latestHistoryEntry(), DateTime.fromMicrosecondsSinceEpoch(0));
  });
}
