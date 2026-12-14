import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:macless_haystack/accessory/accessory_dto.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:macless_haystack/item_management/web_download.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class ItemExportMenu extends StatelessWidget {
  /// The accessory to export from
  final Accessory? accessory;

  /// Displays a bottom sheet with export options.
  ///
  /// The accessory can be exported to a JSON file or the
  /// key parameters can be exported separately.
  const ItemExportMenu({
    super.key,
    required this.accessory,
  });

  /// Shows the export options for the [accessory].
  void showKeyExportSheet(BuildContext outerContext) {
    showModalBottomSheet(
        context: outerContext,
        builder: (BuildContext context) {
          final l10n = AppLocalizations.of(context);
          final registry =
              Provider.of<AccessoryRegistry>(context, listen: false);
          return SafeArea(
            child: ListView(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              children: [
                ListTile(
                  trailing: IconButton(
                    tooltip: l10n.about,
                    onPressed: () {
                      _showKeyExplanationAlert(context);
                    },
                    icon: const Icon(Icons.info),
                  ),
                ),
                ListTile(
                  title: Text(l10n.exportAllAccessoriesJson),
                  onTap: () async {
                    var accessories =
                        Provider.of<AccessoryRegistry>(context, listen: false)
                            .accessories;
                    await _exportAccessoriesAsJSON(accessories);
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                ),
                if (accessory == null)
                  ...registry.accessories.map(
                    (item) => ListTile(
                      title: Text(l10n.exportKeysForAccessory(item.name)),
                      onTap: () {
                        Navigator.pop(context);
                        ItemExportMenu(accessory: item)
                            .showKeyExportSheet(outerContext);
                      },
                    ),
                  ),
                if (accessory != null) ...[
                  ListTile(
                    title:
                        Text(AppLocalizations.of(context).exportAccessoryJson),
                    onTap: () async {
                      await _exportAccessoriesAsJSON([accessory!]);
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context)
                        .exportHashedAdvertisementKey),
                    onTap: () async {
                      var advertisementKey =
                          await accessory!.getHashedAdvertisementKey();
                      SharePlus.instance
                          .share(ShareParams(text: advertisementKey));
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  ListTile(
                    title: Text(
                        AppLocalizations.of(context).exportAdvertisementKey),
                    onTap: () async {
                      var advertisementKey =
                          await accessory!.getAdvertisementKey();
                      SharePlus.instance
                          .share(ShareParams(text: advertisementKey));
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  ListTile(
                    title: Text(AppLocalizations.of(context).exportPrivateKey),
                    onTap: () async {
                      var privateKey = await accessory!.getPrivateKey();
                      SharePlus.instance.share(ShareParams(text: privateKey));
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ],
            ),
          );
        });
  }

  /// Export the serialized [accessories] as a JSON file.
  ///
  /// The OpenHaystack export format is used for interoperability with
  /// the desktop app.
  Future<void> _exportAccessoriesAsJSON(List<Accessory> accessories) async {
    const filename = 'accessories.json';
    // Convert accessories to export format
    List<AccessoryDTO> exportAccessories = [];
    for (Accessory accessory in accessories) {
      String privateKey = await accessory.getPrivateKey();

      List<String> additionalPrivateKeys =
          await accessory.getAdditionalPrivateKeys();

      exportAccessories.add(AccessoryDTO(
          id: int.tryParse(accessory.id) ?? 0,
          colorComponents: [
            accessory.color.r / 255,
            accessory.color.g / 255,
            accessory.color.b / 255,
            accessory.color.a,
          ],
          name: accessory.name,
          privateKey: privateKey,
          icon: accessory.rawIcon,
          isActive: accessory.isActive,
          additionalKeys: additionalPrivateKeys));
    }
    JsonEncoder encoder = const JsonEncoder.withIndent('  '); // format output
    String encodedAccessories = encoder.convert(exportAccessories);

    if (kIsWeb) {
      downloadText(encodedAccessories, filename, 'application/json');
    } else {
      // Create temporary directory to store export file
      Directory tempDir = await getTemporaryDirectory();
      String path = tempDir.path;

      // Create file and write accessories as json

      File file = File('$path/$filename');

      await file.writeAsString(encodedAccessories);
      // Share export file over os share dialog

      SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: filename,
        ),
      );
    }
  }

  /// Show an explanation how the different key types are used.
  Future<void> _showKeyExplanationAlert(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).keyOverview),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(AppLocalizations.of(context).privateKey,
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(AppLocalizations.of(context).privateKeyDescription),
                Text(AppLocalizations.of(context).advertisementKey,
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(AppLocalizations.of(context).advertisementKeyDescription),
                Text(AppLocalizations.of(context).hashedAdvertisementKey,
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(AppLocalizations.of(context)
                    .hashedAdvertisementKeyDescription),
                Text(AppLocalizations.of(context).accessory,
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text(AppLocalizations.of(context).accessoryDescription),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(AppLocalizations.of(context).close),
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context).accessoryActions,
      onPressed: () {
        showKeyExportSheet(context);
      },
      icon: const Icon(Icons.more_vert),
    );
  }
}
