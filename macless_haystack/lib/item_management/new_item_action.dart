import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/item_management/item_file_import.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class NewKeyAction extends StatelessWidget {
  /// If the action button is small.
  final bool mini;

  /// Displays a floating button used to access the accessory creation menu.
  ///
  /// A new accessory can be created or an existing one imported manually.
  const NewKeyAction({
    super.key,
    this.mini = false,
  });

  Future<void> importFromJson(BuildContext context) async {
    final result = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
      dialogTitle: AppLocalizations.of(context).selectAccessoryConfiguration,
    );

    if (result == null || !context.mounted) {
      return;
    }

    final fileBytes = await result.readAsBytes();
    if (!context.mounted) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ItemFileImport(bytes: fileBytes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      mini: mini,
      heroTag: null,
      onPressed: () => importFromJson(context),
      tooltip: AppLocalizations.of(context).importFromJson,
      child: const Icon(Icons.add),
    );
  }
}
