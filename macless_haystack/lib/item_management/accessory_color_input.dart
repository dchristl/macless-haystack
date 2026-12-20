import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/accessory/accessory_color_selector.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class AccessoryColorInput extends StatelessWidget {
  /// The inititial color value
  final Color color;

  /// Callback called when the color is changed. Parameter is null
  /// if color did not change
  final ValueChanged<Color?> changeListener;

  /// Displays a color selection input that previews the current selection.
  const AccessoryColorInput({
    super.key,
    required this.color,
    required this.changeListener,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Row(
        children: [
          Text(AppLocalizations.of(context).colorLabel),
          Icon(
            Icons.circle,
            color: color,
          ),
          const Spacer(),
          OutlinedButton(
            child: Text(AppLocalizations.of(context).change),
            onPressed: () async {
              Color? selectedColor =
                  await AccessoryColorSelector.showColorSelection(
                      context, color);
              changeListener(selectedColor);
            },
          ),
        ],
      ),
    );
  }
}
