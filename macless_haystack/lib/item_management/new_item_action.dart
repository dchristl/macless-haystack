import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/item_management/item_creation.dart';
import 'package:macless_haystack/item_management/item_file_import.dart';
import 'package:macless_haystack/item_management/item_import.dart';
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

  /// Display a bottom sheet with creation options.
  void showCreationSheet(BuildContext context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  title: Text(AppLocalizations.of(context).importAccessory),
                  leading: const Icon(Icons.import_export),
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AccessoryImport()),
                    );
                  },
                ),
                ListTile(
                  title: Text(AppLocalizations.of(context).importFromJson),
                  leading: const Icon(Icons.description),
                  onTap: () async {
                    final result = await FilePicker.pickFile(
                      type: FileType.custom,
                      allowedExtensions: ['json'],
                      dialogTitle: AppLocalizations.of(context)
                          .selectAccessoryConfiguration,
                    );

                    if (result != null && context.mounted) {
                      final fileBytes = await result.readAsBytes();
                      if (!context.mounted) {
                        return;
                      }
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ItemFileImport(bytes: fileBytes),
                          ));
                    }
                  },
                ),
                ListTile(
                  title: Text(AppLocalizations.of(context).createNewAccessory),
                  leading: const Icon(Icons.add_box),
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AccessoryGeneration()),
                    );
                  },
                ),
              ],
            ),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      mini: mini,
      heroTag: null,
      onPressed: () {
        showCreationSheet(context);
      },
      tooltip: AppLocalizations.of(context).create,
      child: const Icon(Icons.add),
    );
  }
}
