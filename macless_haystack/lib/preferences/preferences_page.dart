import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:macless_haystack/location/location_model.dart';
import 'package:macless_haystack/preferences/user_preferences_model.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:macless_haystack/build_info.dart';
import 'package:macless_haystack/deployment/hyperlink.dart';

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: <Widget>[
          getLocationTile(),
          getFetchOnStartupTile(),
          _textSettingTile(
            controller: _urlController,
            label: 'Url to macless haystack endpoint',
            obscureText: false,
            onChanged: (value) => Settings.setValue(endpointUrl, value),
          ),
          _textSettingTile(
            controller: _userController,
            label: 'Username for endpoint',
            obscureText: false,
            onChanged: (value) => Settings.setValue(endpointUser, value),
          ),
          _textSettingTile(
            controller: _passwordController,
            label: 'Password for endpoint',
            obscureText: true,
            onChanged: (value) => Settings.setValue(endpointPass, value),
          ),
          ListTile(
            title: const Text('Number of days to fetch location'),
            trailing: DropdownButton<int>(
              value: _numberOfDays,
              items: List.generate(
                8,
                (index) => DropdownMenuItem<int>(
                  value: index,
                  child: Text(index == 0 ? 'latest location only' : '$index'),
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
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.pop(context, dialogController.text),
                  child: const Text('Save'),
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
        padding:
            WidgetStateProperty.all<EdgeInsets>(const EdgeInsets.all(10)),
        foregroundColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) => Colors.white,
        ),
        backgroundColor: WidgetStateProperty.resolveWith<Color?>(
          (Set<WidgetState> states) => Colors.indigo,
        ),
      ),
      child: const Text('About'),
      onPressed: () => showAboutDialog(
        context: context,
        applicationVersion: appBuildInfo,
        children: const <Widget>[
          Text('If you like this project, you can support its development:'),
          Hyperlink(
            target: 'https://www.buymeacoffee.com/dchristl',
            text: 'Buy me a coffee',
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
      title: const Text('Show this devices location'),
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
      title: const Text('Fetch locations on startup'),
      onChanged: (value) async {
        await Settings.setValue(fetchLocationOnStartupKey, value);
        setState(() {});
      },
    );
  }
}
