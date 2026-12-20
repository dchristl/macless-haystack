import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class AccessoryNameInput extends StatelessWidget {
  final ValueChanged<String?>? onSaved;
  final ValueChanged<String>? onChanged;

  /// The initial accessory name
  final String? initialValue;

  /// Displays an input field with validation for an accessory name.
  const AccessoryNameInput({
    super.key,
    this.onSaved,
    this.initialValue,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context).nameLabel,
        ),
        validator: (value) {
          if (value == null) {
            return AppLocalizations.of(context).nameRequired;
          }
          if (value.isEmpty || value.length > 30) {
            return AppLocalizations.of(context).nameLength;
          }
          return null;
        },
        onSaved: onSaved,
        onChanged: onChanged,
        initialValue: initialValue,
      ),
    );
  }
}
