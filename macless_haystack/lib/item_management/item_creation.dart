import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/findMy/find_my_controller.dart';
import 'package:macless_haystack/item_management/accessory_color_input.dart';
import 'package:macless_haystack/item_management/accessory_icon_input.dart';
import 'package:macless_haystack/item_management/accessory_name_input.dart';
import 'package:macless_haystack/deployment/deployment_instructions.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class AccessoryGeneration extends StatefulWidget {
  /// Displays a page to create a new accessory.
  ///
  /// The parameters of the new accessory can be input in text fields.
  const AccessoryGeneration({super.key});
  @override
  State<StatefulWidget> createState() {
    return _AccessoryGenerationState();
  }
}

class _AccessoryGenerationState extends State<AccessoryGeneration> {
  /// Stores the properties of the new accessory.
  Accessory newAccessory = Accessory(
      id: '',
      name: '',
      hashedPublicKey: '',
      datePublished: DateTime.now(),
      hashesWithTS: {},
      locationHistory: [],
      lastBatteryStatus: null,
      additionalKeys: List.empty());

  /// Stores the advertisement key of the newly created accessory.
  String? advertisementKey;

  final _formKey = GlobalKey<FormState>();

  /// Creates a new accessory with a new key pair.
  Future<bool> createAccessory(BuildContext context) async {
    if (_formKey.currentState != null) {
      if (_formKey.currentState!.validate()) {
        _formKey.currentState!.save();

        var keyPair = await FindMyController.generateKeyPair();
        advertisementKey = keyPair.getBase64AdvertisementKey();
        newAccessory.hashedPublicKey = keyPair.hashedPublicKey;
        if (context.mounted) {
          AccessoryRegistry accessoryRegistry =
              Provider.of<AccessoryRegistry>(context, listen: false);
          await accessoryRegistry.addAccessory(newAccessory);
        }
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).createNewAccessory),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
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
              ListTile(
                title: Text(AppLocalizations.of(context).secureKeyPairNotice),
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
                title: OutlinedButton(
                  child: Text(AppLocalizations.of(context).createOnly),
                  onPressed: () async {
                    var created = await createAccessory(context);
                    if (created && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                ),
              ),
              ListTile(
                title: ElevatedButton(
                  child: Text(AppLocalizations.of(context).createAndDeploy),
                  onPressed: () async {
                    var created = await createAccessory(context);
                    if (created && context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => DeploymentInstructions(
                                  advertisementKey:
                                      advertisementKey ?? '<ADVERTISEMENT_KEY>',
                                )),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
