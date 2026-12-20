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
    this.accessory,
  });

  Future<void> exportAccessoryJson() async {
    await _exportAccessoriesAsJSON([accessory!]);
  }

  Future<void> exportHashedAdvertisementKey() async {
    final advertisementKey = await accessory!.getHashedAdvertisementKey();
    await SharePlus.instance.share(ShareParams(text: advertisementKey));
  }

  Future<void> exportAdvertisementKey() async {
    final advertisementKey = await accessory!.getAdvertisementKey();
    await SharePlus.instance.share(ShareParams(text: advertisementKey));
  }

  Future<void> exportPrivateKey() async {
    final privateKey = await accessory!.getPrivateKey();
    await SharePlus.instance.share(ShareParams(text: privateKey));
  }

  /// Shows the export options for the [accessory].
  void showKeyExportSheet(BuildContext outerContext) {
    showModalBottomSheet(
        context: outerContext,
        builder: (BuildContext context) {
          final l10n = AppLocalizations.of(context);
          return SafeArea(
            child: ListView(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              children: [
                if (accessory == null)
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(l10n.exportAllAccessoriesJson),
                    onTap: () async {
                      final accessories =
                          Provider.of<AccessoryRegistry>(context, listen: false)
                              .accessories;
                      await _exportAccessoriesAsJSON(accessories);
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                if (accessory != null) ...[
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(l10n.exportAccessoryJson),
                    onTap: () async {
                      await exportAccessoryJson();
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.key_outlined),
                    title: Text(l10n.exportHashedAdvertisementKey),
                    onTap: () async {
                      await exportHashedAdvertisementKey();
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.bluetooth),
                    title: Text(l10n.exportAdvertisementKey),
                    onTap: () async {
                      await exportAdvertisementKey();
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: Text(l10n.exportPrivateKey),
                    onTap: () async {
                      await exportPrivateKey();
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
