import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/item_management/new_item_action.dart';

class NoAccessoriesPlaceholder extends StatelessWidget {
  /// Displays a message that no accessories are present.
  ///
  /// Allows the user to quickly add a new accessory.
  const NoAccessoriesPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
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
          const Text(
            'No accessories yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Add or import an accessory to see its location here.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              const NewKeyAction().showCreationSheet(context);
            },
            icon: const Icon(Icons.add),
            label: const Text('Add accessory'),
          ),
        ],
      ),
    );
  }
}
