import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/findMy/find_my_controller.dart';
import 'package:macless_haystack/item_management/accessory_color_input.dart';
import 'package:macless_haystack/item_management/accessory_icon_input.dart';
import 'package:macless_haystack/item_management/accessory_id_input.dart';
import 'package:macless_haystack/item_management/accessory_name_input.dart';
import 'package:macless_haystack/item_management/accessory_pk_input.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class AccessoryImport extends StatefulWidget {
  /// Displays an input form to manually import an accessory.
  const AccessoryImport({super.key});

  @override
  State<AccessoryImport> createState() => _AccessoryImportState();
}

class _AccessoryImportState extends State<AccessoryImport> {
  /// Stores the properties of the accessory to import.
  Accessory newAccessory = Accessory(
      id: '',
      name: '',
      hashedPublicKey: '',
      datePublished: DateTime.now(),
      hashesWithTS: {},
      locationHistory: [],
      lastBatteryStatus: null,
      additionalKeys: List.empty());
  String privateKey = '';

  final _formKey = GlobalKey<FormState>();

  /// Imports the private key to the key store.
  Future<void> importKey(BuildContext context) async {
    if (_formKey.currentState != null) {
      if (_formKey.currentState!.validate()) {
        _formKey.currentState!.save();
        try {
          var keyPair = await FindMyController.importKeyPair(privateKey);
          newAccessory.hashedPublicKey = keyPair.hashedPublicKey;
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).keyImportFailed),
              ),
            );
          }
        }
        var keyPair = await FindMyController.importKeyPair(privateKey);
        newAccessory.hashedPublicKey = keyPair.hashedPublicKey;

        if (context.mounted) {
          AccessoryRegistry accessoryRegistry =
              Provider.of<AccessoryRegistry>(context, listen: false);
          accessoryRegistry.addAccessory(newAccessory);
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).importAccessory),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ListTile(
                title: Text(AppLocalizations.of(context).keyImportDescription),
              ),
              AccessoryIdInput(
                changeListener: (id) => setState(() {
                  newAccessory.id = id!;
                }),
              ),
              AccessoryNameInput(
                onSaved: (name) => setState(() {
                  newAccessory.name = name!;
                }),
              ),
              AccessoryIconInput(
                initialIcon: newAccessory.icon,
                iconString: newAccessory.rawIcon,
                color: newAccessory.color,
                changeListener: (String? selectedIcon) {
                  if (selectedIcon != null) {
                    setState(() {
                      newAccessory.setIcon(selectedIcon);
                    });
                  }
                },
              ),
              AccessoryColorInput(
                color: newAccessory.color,
                changeListener: (Color? selectedColor) {
                  if (selectedColor != null) {
                    setState(() {
                      newAccessory.color = selectedColor;
                    });
                  }
                },
              ),
              AccessoryPrivateKeyInput(
                changeListener: (String? privateKeyVal) async {
                  if (privateKeyVal != null) {
                    setState(() {
                      privateKey = privateKeyVal;
                    });
                  }
                },
              ),
              SwitchListTile(
                value: newAccessory.isActive,
                title: Text(AppLocalizations.of(context).isActive),
                onChanged: (checked) {
                  setState(() {
                    newAccessory.isActive = checked;
                  });
                },
              ),
              ListTile(
                title: ElevatedButton(
                  child: Text(AppLocalizations.of(context).import),
                  onPressed: () => importKey(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
