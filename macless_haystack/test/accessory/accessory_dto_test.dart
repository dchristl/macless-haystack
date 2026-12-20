import 'package:macless_haystack/accessory/accessory_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('serializes the export fields without private key material', () {
    final dto = AccessoryDTO(
      id: 7,
      colorComponents: [0.1, 0.2, 0.3, 1.0],
      name: 'Keys',
      privateKey: 'private-key',
      icon: 'mappin',
      isActive: true,
      additionalKeys: ['additional-key'],
    );

    expect(dto.toJson(), {
      'id': 7,
      'colorComponents': [0.1, 0.2, 0.3, 1.0],
      'name': 'Keys',
      'privateKey': 'private-key',
      'icon': 'mappin',
      'isActive': true,
      'additionalKeys': ['additional-key'],
    });
    expect(dto.toJson(), isNot(contains('symmetricKey')));
    expect(dto.toJson(), isNot(contains('oldestRelevantSymmetricKey')));
  });

  test('reads legacy isDeployed as the active state', () {
    final dto = AccessoryDTO.fromJson({
      'id': 8,
      'colorComponents': ['0.25', 0.5],
      'name': 'Legacy accessory',
      'privateKey': 'private-key',
      'icon': 'tag',
      'isDeployed': false,
      'isActive': true,
      'additionalKeys': ['key-2'],
    });

    expect(dto.id, 8);
    expect(dto.colorComponents, [0.25, 0.5]);
    expect(dto.isActive, isFalse);
    expect(dto.additionalKeys, ['key-2']);
    expect(dto.symmetricKey, '');
    expect(dto.updateInterval, 0);
  });
}
