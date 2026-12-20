import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:provider/provider.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/location/location_model.dart';
import 'package:macless_haystack/preferences/user_preferences_model.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:macless_haystack/build_info.dart';
import 'package:macless_haystack/deployment/hyperlink.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class PreferencesPage extends StatefulWidget {
  /// Displays this preferences page with information about the app.
  const PreferencesPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _PreferencesPageState();
  }
}

class _PreferencesPageState extends State<PreferencesPage> {
  late final TextEditingController _urlController;
  late final TextEditingController _userController;
  late final TextEditingController _passwordController;
  late int _numberOfDays;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(
      text: Settings.getValue<String>(
        endpointUrl,
        defaultValue: 'http://localhost:6176',
      ),
    );
    _userController = TextEditingController(
      text: Settings.getValue<String>(endpointUser, defaultValue: ''),
    );
    _passwordController = TextEditingController(
      text: Settings.getValue<String>(endpointPass, defaultValue: ''),
    );
    final storedDays =
        Settings.getValue<int>(numberOfDaysToFetch, defaultValue: 7) ?? 7;
    _numberOfDays = storedDays >= 0 && storedDays <= 7 ? storedDays : 7;
  }

  @override
  void dispose() {
    _urlController.dispose();
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: <Widget>[
          getLocationTile(),
          getGeocodingTile(),
          getFetchOnStartupTile(),
          _textSettingTile(
            controller: _urlController,
            label: l10n.endpointUrl,
            obscureText: false,
            onChanged: (value) => Settings.setValue(endpointUrl, value),
          ),
          _textSettingTile(
            controller: _userController,
            label: l10n.endpointUsername,
            obscureText: false,
            onChanged: (value) => Settings.setValue(endpointUser, value),
          ),
          _textSettingTile(
            controller: _passwordController,
            label: l10n.endpointPassword,
            obscureText: true,
            onChanged: (value) => Settings.setValue(endpointPass, value),
          ),
          ListTile(
            title: Text(l10n.daysToFetch),
            trailing: DropdownButton<int>(
              value: _numberOfDays,
              items: List.generate(
                8,
                (index) => DropdownMenuItem<int>(
                  value: index,
                  child: Text(index == 0 ? l10n.latestLocationOnly : '$index'),
                ),
              ),
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => _numberOfDays = value);
                Settings.setValue(numberOfDaysToFetch, value);
              },
            ),
          ),
          ListTile(
            title: getAbout(),
          ),
        ],
      ),
    );
  }

  Widget _textSettingTile({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required ValueChanged<String> onChanged,
  }) {
    return ListTile(
      title: Text(label),
      subtitle: Text(
        obscureText && controller.text.isNotEmpty
            ? '********'
            : controller.text,
      ),
      onTap: () async {
        final value = await showDialog<String>(
          context: context,
          builder: (context) {
            final dialogController =
                TextEditingController(text: controller.text);
            return AlertDialog(
              title: Text(label),
              content: TextField(
                controller: dialogController,
                obscureText: obscureText,
                autofocus: true,
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context).cancel),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context, dialogController.text),
                  child: Text(AppLocalizations.of(context).save),
                ),
              ],
            );
          },
        );
        if (value != null) {
          controller.text = value;
          onChanged(value);
          setState(() {});
        }
      },
    );
  }

  TextButton getAbout() {
    return TextButton(
      style: ButtonStyle(
        padding: WidgetStateProperty.all<EdgeInsets>(const EdgeInsets.all(10)),
        foregroundColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) => Colors.white,
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) => Colors.indigo,
        ),
      ),
      child: Text(AppLocalizations.of(context).about),
      onPressed: () => showAboutDialog(
        context: context,
        applicationVersion: appBuildInfo,
        children: <Widget>[
          Text(AppLocalizations.of(context).supportDevelopment),
          Hyperlink(
            target: 'https://www.buymeacoffee.com/dchristl',
            text: AppLocalizations.of(context).buyMeACoffee,
          ),
        ],
      ),
    );
  }

  Widget getLocationTile() {
    return SwitchListTile(
      value: Settings.getValue<bool>(
            locationAccessWantedKey,
            defaultValue: false,
          ) ??
          false,
      title: Text(AppLocalizations.of(context).showDeviceLocation),
      onChanged: (showLocation) async {
        await Settings.setValue(locationAccessWantedKey, showLocation);
        if (!mounted) {
          return;
        }
        var userPreferences =
            Provider.of<UserPreferences>(context, listen: false);
        await userPreferences.setLocationPreference(showLocation);
        if (!mounted) {
          return;
        }

        var locationModel = Provider.of<LocationModel>(context, listen: false);
        if (showLocation) {
          locationModel.requestLocationUpdates();
        } else {
          locationModel.cancelLocationUpdates();
        }
        setState(() {});
      },
    );
  }

  Widget getFetchOnStartupTile() {
    return SwitchListTile(
      value: Settings.getValue<bool>(
            fetchLocationOnStartupKey,
            defaultValue: true,
          ) ??
          true,
      title: Text(AppLocalizations.of(context).fetchLocationsOnStartup),
      onChanged: (value) async {
        await Settings.setValue(fetchLocationOnStartupKey, value);
        setState(() {});
      },
    );
  }

  Widget getGeocodingTile() {
    final l10n = AppLocalizations.of(context);
    final usesPhoton = kIsWeb || defaultTargetPlatform == TargetPlatform.linux;
    final description = defaultTargetPlatform == TargetPlatform.android
        ? l10n.geocodingDescriptionAndroid
        : l10n.geocodingDescriptionSystem;
    return SwitchListTile(
      value: Settings.getValue<bool>(
            geocodingEnabledKey,
            defaultValue: false,
          ) ??
          false,
      title: Text(l10n.enableGeocoding),
      subtitle: usesPhoton
          ? Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.geocodingDescriptionWebPrefix),
                Hyperlink(
                  target: 'https://photon.komoot.io/',
                  text: 'Photon',
                ),
                Text(l10n.geocodingDescriptionWebSuffix),
              ],
            )
          : Text(description),
      onChanged: (enabled) async {
        await Settings.setValue(geocodingEnabledKey, enabled);
        if (!mounted) {
          return;
        }
        final locationModel =
            Provider.of<LocationModel>(context, listen: false);
        final accessoryRegistry =
            Provider.of<AccessoryRegistry>(context, listen: false);
        locationModel.setGeocodingEnabled(enabled);
        accessoryRegistry.refreshGeocoding();
        setState(() {});
      },
    );
  }
}
