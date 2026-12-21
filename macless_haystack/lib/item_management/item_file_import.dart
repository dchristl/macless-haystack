import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:macless_haystack/accessory/accessory_dto.dart';
import 'package:macless_haystack/accessory/accessory_icon.dart';
import 'package:macless_haystack/accessory/accessory_icon_model.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/findMy/find_my_controller.dart';
import 'package:macless_haystack/item_management/loading_spinner.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class ItemFileImport extends StatefulWidget {
  /// The path to the file to import from.
  final Uint8List bytes;

  /// Lets the user select which accessories to import from a file.
  ///
  /// Displays the accessories contained in the import file.
  /// The user can then select the accessories to import.
  const ItemFileImport({
    super.key,
    required this.bytes,
  });

  @override
  State<StatefulWidget> createState() {
    return _ItemFileImportState();
  }
}

class _ItemFileImportState extends State<ItemFileImport> {
  /// The accessory information stored in the file
  List<AccessoryDTO>? accessories;

  /// Stores which accessories are selected.
  List<bool>? selected;

  /// Stores which accessory details are expanded
  List<bool>? expanded;

  /// Flag if the passed file can not be imported.
  bool hasError = false;

  /// Stores the reason for the error condition.
  String? errorText;

  @override
  void initState() {
    super.initState();

    unawaited(_initStateAsync(widget.bytes));
  }

  Future<void> _initStateAsync(Uint8List bytes) async {
    // Parse the JSON file and read all contained accessories
    try {
      var accessoryDTOs = await _parseAccessories(bytes);

      setState(() {
        accessories = accessoryDTOs;
        selected = accessoryDTOs.map((_) => true).toList();
        expanded = accessoryDTOs.map((_) => false).toList();
      });
    } catch (e) {
      setState(() {
        hasError = true;
        errorText = AppLocalizations.of(context).parseJsonError;
      });
    }
  }

  /// Parse the JSON encoded accessories from the file stored at [filePath].
  Future<List<AccessoryDTO>> _parseAccessories(Uint8List bytes) async {
    String encodedContent = utf8.decode(bytes);

    List<dynamic> content = jsonDecode(encodedContent);
    var accessoryDTOs =
        content.map((json) => AccessoryDTO.fromJson(json)).toList();

    return accessoryDTOs;
  }

  /// Import the selected accessories.
  Future<void> _importSelectedAccessories() async {
    if (accessories == null) {
      return; // File not parsed. Do nothing.
    }

    var registry = Provider.of<AccessoryRegistry>(context, listen: false);

    for (var i = 0; i < accessories!.length; i++) {
      var accessoryDTO = accessories![i];
      var shouldImport = selected?[i] ?? false;

      if (shouldImport) {
        await _importAccessory(registry, accessoryDTO);
      }
    }

    var nrOfImports = selected?.fold<int>(
            0,
            (previousValue, element) =>
                element ? previousValue + 1 : previousValue) ??
        0;
    if (nrOfImports > 0) {
      if (!mounted) {
        return;
      }
      var snackbar = SnackBar(
        content: Text(
          AppLocalizations.of(context).successfullyImported(nrOfImports),
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(snackbar);
    }
  }

  /// Import a specific [accessory] by converting the DTO to the internal representation.
  Future<void> _importAccessory(
      AccessoryRegistry registry, AccessoryDTO accessoryDTO) async {
    Color color = _colorFromComponents(accessoryDTO.colorComponents);
    String icon = AccessoryIconModel.icons.contains(accessoryDTO.icon)
        ? accessoryDTO.icon
        : 'mappin';

    List<String> additionalPublicKeys = await Stream.fromIterable(
            accessoryDTO.additionalKeys as List)
        .asyncMap((addPrivKey) => FindMyController.importKeyPair(addPrivKey))
        .map((event) => event.hashedPublicKey)
        .toList();

    var keyPair = await FindMyController.importKeyPair(accessoryDTO.privateKey);

    Accessory newAccessory = Accessory(
        datePublished: DateTime(1970),
        hashedPublicKey: keyPair.hashedPublicKey,
        id: accessoryDTO.id.toString(),
        name: accessoryDTO.name,
        color: color,
        icon: icon,
        isActive: accessoryDTO.isActive,
        lastLocation: null,
        hashesWithTS: {},
        locationHistory: [],
        lastBatteryStatus: null,
        additionalKeys: additionalPublicKeys);

    await registry.addAccessory(newAccessory);
  }

  @override
  Widget build(BuildContext context) {
    if (hasError) {
      return _buildScaffold(Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context).importError,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                  errorText ?? AppLocalizations.of(context).unknownImportError),
            ),
          ],
        ),
      ));
    }

    if (accessories == null) {
      return _buildScaffold(const LoadingSpinner());
    }

    return _buildScaffold(
      SingleChildScrollView(
        child: ExpansionPanelList(
          expansionCallback: (int index, bool isExpanded) {
            setState(() {
              expanded?[index] = !isExpanded;
            });
          },
          children: accessories
                  ?.asMap()
                  .map((idx, accessory) => MapEntry(
                      idx,
                      ExpansionPanel(
                        headerBuilder:
                            (BuildContext context, bool isExpanded) => ListTile(
                          leading: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                  value: selected?[idx] ?? false,
                                  onChanged: (newState) {
                                    if (newState != null) {
                                      setState(() {
                                        selected?[idx] = newState;
                                      });
                                    }
                                  }),
                              const SizedBox(width: 8),
                              AccessoryIcon(
                                icon: AccessoryIconModel.mapIcon(
                                      accessory.icon,
                                    ) ??
                                    Icons.place,
                                color: _colorFromComponents(
                                  accessory.colorComponents,
                                ),
                                size: 24,
                              ),
                            ],
                          ),
                          title: Text(accessory.name),
                        ),
                        body: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24.0, vertical: 8.0),
                          child: Column(
                            children: [
                              _buildProperty(AppLocalizations.of(context).id,
                                  accessory.id.toString()),
                              _buildProperty(AppLocalizations.of(context).name,
                                  accessory.name),
                              _buildProperty(AppLocalizations.of(context).color,
                                  accessory.colorComponents.toString()),
                              _buildProperty(AppLocalizations.of(context).icon,
                                  accessory.icon),
                              _buildProperty(
                                  'privateKey',
                                  accessory.privateKey.replaceRange(
                                    4,
                                    accessory.privateKey.length - 4,
                                    '*' * (accessory.privateKey.length - 8),
                                  )),
                              _buildProperty(
                                  'isActive', accessory.isActive.toString()),
                              _buildProperty(
                                  'additionalKeys',
                                  accessory.additionalKeys?.length.toString() ??
                                      '0'),
                            ],
                          ),
                        ),
                        isExpanded: expanded?[idx] ?? false,
                      )))
                  .values
                  .toList() ??
              [],
        ),
      ),
    );
  }

  Color _colorFromComponents(List<double> components) {
    if (components.length != 4) {
      return Colors.grey;
    }

    int red = (components[0] * 255).round();
    int green = (components[1] * 255).round();
    int blue = (components[2] * 255).round();
    double opacity = components[3];
    return Color.fromRGBO(red, green, blue, opacity);
  }

  /// Display a key-value property.
  Widget _buildProperty(String key, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$key: ',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        Flexible(child: Text(value)),
      ],
    );
  }

  /// Surround the [body] widget with a [Scaffold] widget.
  Widget _buildScaffold(Widget body) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).selectAccessories),
        actions: [
          ElevatedButton(
            onPressed: () {
              if (accessories != null) {
                _importSelectedAccessories();
                Navigator.of(context, rootNavigator: true).pop();
              }
            },
            child: Text(AppLocalizations.of(context).import),
          ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}
