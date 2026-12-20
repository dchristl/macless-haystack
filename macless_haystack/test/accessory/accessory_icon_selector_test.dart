import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/accessory/accessory_icon_selector.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

void main() {
  testWidgets('icon selector exposes an accessible change tooltip',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: AccessoryIconSelector(
          icon: 'mappin',
          color: Colors.blue,
          iconChanged: (_) {},
        ),
      ),
    );

    expect(find.byTooltip('Change'), findsOneWidget);
  });
}
