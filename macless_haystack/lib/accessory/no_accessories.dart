import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';
import 'package:macless_haystack/item_management/new_item_action.dart';

class NoAccessoriesPlaceholder extends StatelessWidget {
  /// Displays a message that no accessories are present.
  ///
  /// Allows the user to quickly add a new accessory.
  const NoAccessoriesPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.location_searching,
            size: 56,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noAccessories,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.addAccessoryHint,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              const NewKeyAction().showCreationSheet(context);
            },
            icon: const Icon(Icons.add),
            label: Text(l10n.addAccessory),
          ),
        ],
      ),
    );
  }
}
