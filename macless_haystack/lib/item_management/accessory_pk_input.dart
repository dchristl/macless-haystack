import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class AccessoryPrivateKeyInput extends StatelessWidget {
  final ValueChanged<String?> changeListener;

  /// Displays an input field with validation for a Base64 encoded accessory private key.
  const AccessoryPrivateKeyInput({
    super.key,
    required this.changeListener,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: TextFormField(
        decoration: InputDecoration(
          hintText: 'SGVsbG8gV29ybGQhCg==',
          labelText: AppLocalizations.of(context).privateKeyBase64,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return AppLocalizations.of(context).privateKeyRequired;
          }
          try {
            var removeEscaping =
                value.replaceAll('\\', '').replaceAll('\n', '');
            base64Decode(removeEscaping);
          } catch (e) {
            return AppLocalizations.of(context).invalidBase64Key;
          }
          return null;
        },
        onSaved: (newValue) =>
            changeListener(newValue?.replaceAll('\\', '').replaceAll('\n', '')),
      ),
    );
  }
}
