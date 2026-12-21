import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/accessory/accessory_icon.dart';
import 'package:macless_haystack/item_management/item_file_import.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

void main() {
  testWidgets('import list shows the accessory icon and color', (tester) async {
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode([
      {
        'id': 1,
        'colorComponents': [1.0, 0.0, 0.0, 1.0],
        'name': 'Car',
        'privateKey': 'abcdefghijkl',
        'icon': 'car.fill',
        'isActive': true,
        'additionalKeys': <String>[],
      }
    ])));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ItemFileImport(bytes: bytes),
      ),
    );
    await tester.pumpAndSettle();

    final accessoryIcon = tester.widget<AccessoryIcon>(
      find.byType(AccessoryIcon),
    );
    expect(accessoryIcon.icon, Icons.directions_car);
    expect(
      accessoryIcon.color,
      const Color.fromRGBO(255, 0, 0, 1),
    );
  });
}
