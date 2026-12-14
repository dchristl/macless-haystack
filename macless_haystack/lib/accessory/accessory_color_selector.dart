import 'package:material_ui/material_ui.dart';
// Required because flutter_colorpicker uses Flutter's Material implementation.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter_material;
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class AccessoryColorSelector {
  /// Displays the color selector with the [initialColor] preselected.
  ///
  /// The selected color is returned if the user selects the save option.
  /// Otherwise the selection is discarded with a null return value.
  static Future<Color?> showColorSelection(
      BuildContext context, Color initialColor) async {
    Color currentColor = initialColor;
    return await showDialog<Color>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).pickAColor),
          content: SingleChildScrollView(
              child: flutter_material.MaterialApp(
            debugShowCheckedModeBanner: false,
            home: flutter_material.Material(
              type: flutter_material.MaterialType.transparency,
              child: ColorPicker(
                hexInputBar: true,
                pickerColor: currentColor,
                onColorChanged: (Color newColor) {
                  currentColor = newColor;
                },
              ),
            ),
          )),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            ElevatedButton(
              child: Text(AppLocalizations.of(context).save),
              onPressed: () {
                Navigator.pop(context, currentColor);
              },
            ),
          ],
        );
      },
    );
  }
}
