import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:macless_haystack/accessory/accessory_color_selector.dart';
import 'package:macless_haystack/accessory/accessory_icon.dart';
import 'package:macless_haystack/accessory/accessory_icon_selector.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/item_management/accessory_name_input.dart';
import 'package:macless_haystack/item_management/item_export.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class AccessoryDetail extends StatefulWidget {
  final Accessory accessory;

  /// A page displaying the editable information of a specific [accessory].
  ///
  /// This shows the editable information of a specific [accessory] and
  /// allows the user to edit them.
  const AccessoryDetail({
    super.key,
    required this.accessory,
  });

  @override
  State<StatefulWidget> createState() {
    return _AccessoryDetailState();
  }

// @override
// _AccessoryDetailState createState() => _AccessoryDetailState();
}

class _AccessoryDetailState extends State<AccessoryDetail> {
  // An accessory storing the changed values.
  late Accessory newAccessory;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    // Initialize changed accessory with existing accessory properties.
    newAccessory = widget.accessory.clone();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.accessory.name),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context).accessoryActions,
            icon: const Icon(Icons.more_vert),
            onPressed: _showActionSheet,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Center(
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: AccessoryIcon(
                        size: 100,
                        icon: newAccessory.icon,
                        color: newAccessory.color,
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Color.fromARGB(255, 200, 200, 200),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () async {
                              // Show icon selection
                              String? selectedIcon =
                                  await AccessoryIconSelector.showIconSelection(
                                      context,
                                      newAccessory.rawIcon,
                                      newAccessory.color);
                              if (selectedIcon != null) {
                                setState(() {
                                  newAccessory.setIcon(selectedIcon);
                                });
                                _saveChanges();
                                if (context.mounted) {
                                  // Show color selection only when icon is selected
                                  Color? selectedColor =
                                      await AccessoryColorSelector
                                          .showColorSelection(
                                              context, newAccessory.color);
                                  if (selectedColor != null) {
                                    setState(() {
                                      newAccessory.color = selectedColor;
                                    });
                                    _saveChanges();
                                  }
                                }
                              }
                            },
                            icon: Icon(
                              Icons.edit,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AccessoryNameInput(
                initialValue: newAccessory.name,
                onChanged: (value) {
                  setState(() {
                    newAccessory.name = value;
                  });
                  _saveChanges();
                },
              ),
              SwitchListTile(
                value: newAccessory.isActive,
                title: Text(AppLocalizations.of(context).isActive),
                onChanged: (checked) {
                  setState(() {
                    newAccessory.isActive = checked;
                  });
                  _saveChanges();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _resetAccessory() async {
    final accessoryRegistry =
        Provider.of<AccessoryRegistry>(context, listen: false);
    await accessoryRegistry.deleteData(widget.accessory);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).allAccessoryDataDeleted),
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    final accessoryRegistry =
        Provider.of<AccessoryRegistry>(context, listen: false);
    await accessoryRegistry.editAccessory(widget.accessory, newAccessory);
  }

  void _showActionSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.file_upload_outlined),
              title: Text(AppLocalizations.of(context).exportAccessoryJson),
              onTap: () async {
                final exportMenu = ItemExportMenu(accessory: widget.accessory);
                Navigator.pop(context);
                await exportMenu.exportAccessoryJson();
              },
            ),
            ListTile(
              leading: const Icon(Icons.key_outlined),
              title: Text(
                  AppLocalizations.of(context).exportHashedAdvertisementKey),
              onTap: () async {
                final exportMenu = ItemExportMenu(accessory: widget.accessory);
                Navigator.pop(context);
                await exportMenu.exportHashedAdvertisementKey();
              },
            ),
            ListTile(
              leading: const Icon(Icons.bluetooth),
              title: Text(AppLocalizations.of(context).exportAdvertisementKey),
              onTap: () async {
                final exportMenu = ItemExportMenu(accessory: widget.accessory);
                Navigator.pop(context);
                await exportMenu.exportAdvertisementKey();
              },
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(AppLocalizations.of(context).exportPrivateKey),
              onTap: () async {
                final exportMenu = ItemExportMenu(accessory: widget.accessory);
                Navigator.pop(context);
                await exportMenu.exportPrivateKey();
              },
            ),
            ListTile(
              leading: const Icon(Icons.restore),
              title: Text(AppLocalizations.of(context).resetAccessory),
              onTap: () async {
                Navigator.pop(context);
                await _resetAccessory();
              },
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(AppLocalizations.of(context).deleteAccessory),
              onTap: () async {
                Navigator.pop(context);
                await _deleteAccessory();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAccessory() async {
    final accessoryRegistry =
        Provider.of<AccessoryRegistry>(context, listen: false);
    await accessoryRegistry.removeAccessory(widget.accessory);
    if (mounted) {
      Navigator.pop(context);
    }
  }
}
