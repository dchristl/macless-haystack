import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/location/location_model.dart';
import 'package:macless_haystack/map/map.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows a manual fit button', (tester) async {
    final accessoryRegistry = AccessoryRegistry();
    final locationModel = LocationModel();

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: accessoryRegistry),
            ChangeNotifierProvider.value(value: locationModel),
          ],
          child: const SizedBox(
            width: 400,
            height: 400,
            child: AccessoryMap(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byTooltip('Fit all accessories'), findsOneWidget);

    await tester.tap(find.byTooltip('Fit all accessories'));
    await tester.pump();
  });
}
