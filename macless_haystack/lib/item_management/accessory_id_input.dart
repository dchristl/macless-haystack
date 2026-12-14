import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class AccessoryIdInput extends StatelessWidget {
  final ValueChanged<String?> changeListener;

  /// Displays an input field with validation for an accessory ID.
  const AccessoryIdInput({
    super.key,
    required this.changeListener,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context).idLabel,
        ),
        validator: (value) {
          if (value == null) {
            return AppLocalizations.of(context).idRequired;
          }
          int? parsed = int.tryParse(value);
          if (parsed == null) {
            return AppLocalizations.of(context).idInteger;
          }
          return null;
        },
        onSaved: changeListener,
      ),
    );
  }
}
