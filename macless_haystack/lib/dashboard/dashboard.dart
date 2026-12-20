import 'package:material_ui/material_ui.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:logger/logger.dart';
import 'package:macless_haystack/item_management/refresh_action.dart';
import 'package:macless_haystack/demo/demo_data.dart';
import 'package:provider/provider.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/dashboard/accessory_map_list_vert.dart';
import 'package:macless_haystack/item_management/item_management.dart';
import 'package:macless_haystack/item_management/item_export.dart';
import 'package:macless_haystack/item_management/new_item_action.dart';
import 'package:macless_haystack/location/location_model.dart';
import 'package:macless_haystack/preferences/preferences_page.dart';
import 'package:macless_haystack/preferences/user_preferences_model.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

import '../accessory/accessory_model.dart';

class Dashboard extends StatefulWidget {
  /// Displays the layout for the mobile view of the app.
  ///
  /// The layout is optimized for a vertically aligned small screens.
  /// The functionality is structured in a bottom tab bar for easy access
  /// on mobile devices.
  const Dashboard({super.key});

  @override
  State<StatefulWidget> createState() {
    return _DashboardState();
  }
}

class _DashboardState extends State<Dashboard> {
  bool _isLoadingLocations = false;
  DateTime? _lastLocationUpdate;
  int? _lastLocationCount;

  /// A list of the tabs displayed in the bottom tab bar.
  late final List<Map<String, dynamic>> _tabs = [
    {
      'body': (ctx) => AccessoryMapListVertical(
            loadLocationUpdates: loadLocationUpdates,
            saveOrderUpdatesCallback: saveAccessories,
          ),
      'icon': Icons.place,
      'actionButton': (ctx) => RefreshAction(
            callback: () async {
              await loadLocationUpdates(null);
            },
          ),
    },
    {
      'body': (ctx) => const KeyManagement(),
      'icon': Icons.style,
      'actionButton': (ctx) => const NewKeyAction(),
    },
  ];

  @override
  void initState() {
    super.initState();

    // Initialize models and preferences
    var userPreferences = Provider.of<UserPreferences>(context, listen: false);
    var locationModel = Provider.of<LocationModel>(context, listen: false);
    var locationPreferenceKnown =
        userPreferences.locationPreferenceKnown ?? false;
    var locationAccessWanted = userPreferences.locationAccessWanted ?? false;
    if (!isDemoMode && (!locationPreferenceKnown || locationAccessWanted)) {
      locationModel.requestLocationUpdates();
    }
    // Load new location reports on app start
    if (!isDemoMode &&
        Settings.getValue<bool>(fetchLocationOnStartupKey,
            defaultValue: true)!) {
      loadLocationUpdates(null);
    }
  }

  var logger = Logger(
    printer: PrettyPrinter(),
  );

  /// Fetch location updates for all accessories.
  Future<void> loadLocationUpdates(Accessory? accessory) async {
    var accessoryRegistry =
        Provider.of<AccessoryRegistry>(context, listen: false);
    var inactive = 0;
    Iterable<Accessory> accessories;
    if (accessory == null) {
      accessories = accessoryRegistry.accessories;
      inactive = accessories.where((a) => !a.isActive).length;
    } else {
      accessories = [accessory];
    }
    if (mounted) {
      setState(() {
        _isLoadingLocations = true;
      });
    }
    try {
      var count = await accessoryRegistry
          .loadLocationReports(accessories.where((a) => a.isActive));
      if (mounted) {
        setState(() {
          _isLoadingLocations = false;
          _lastLocationUpdate = DateTime.now();
          _lastLocationCount = count;
        });
      }
      if (mounted && accessories.isNotEmpty) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            content: Text(
              count == 0
                  ? l10n.noNewLocations
                  : l10n.newLocationReportsFound(
                      count,
                      inactive > 0
                          ? l10n.inactiveAccessoriesSkipped(inactive)
                          : '',
                    ),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        );
      }
    } catch (e, stacktrace) {
      logger.e('Error on fetching', error: e, stackTrace: stacktrace);
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        setState(() {
          _isLoadingLocations = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Theme.of(context).colorScheme.error,
            content: Text(
              l10n.couldNotUpdateLocations,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onError,
              ),
            ),
            action: SnackBarAction(
              label: l10n.retry,
              textColor: Theme.of(context).colorScheme.onError,
              onPressed: () {
                loadLocationUpdates(accessory);
              },
            ),
          ),
        );
      }
    }
  }

  /// The selected tab index.
  int _selectedIndex = 0;

  /// Updates the currently displayed tab to [index].
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildTitle(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = _selectedIndex == 0 ? l10n.locations : l10n.accessories;
    if (_selectedIndex != 0) {
      return Text(title);
    }

    final String subtitle;
    if (_isLoadingLocations) {
      subtitle = l10n.updatingLocations;
    } else if (_lastLocationUpdate == null) {
      subtitle = l10n.noUpdateYet;
    } else {
      final time = TimeOfDay.fromDateTime(_lastLocationUpdate!).format(context);
      subtitle = l10n.newReportsAt(_lastLocationCount ?? 0, time);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: _buildTitle(context),
          actions: <Widget>[
            if (_selectedIndex == 0)
              IconButton(
                tooltip: AppLocalizations.of(context).settings,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const PreferencesPage()),
                  );
                },
                icon: const Icon(Icons.settings),
              ),
            if (_selectedIndex == 1) const ItemExportMenu(),
          ],
        ),
        body: _tabs[_selectedIndex]['body'](context),
        bottomNavigationBar: BottomNavigationBar(
          items: _tabs
              .asMap()
              .entries
              .map((entry) => BottomNavigationBarItem(
                    icon: Icon(entry.value['icon']),
                    label: entry.key == 0
                        ? AppLocalizations.of(context).locations
                        : AppLocalizations.of(context).accessories,
                  ))
              .toList(),
          currentIndex: _selectedIndex,
          unselectedItemColor: Theme.of(context).secondaryHeaderColor,
          onTap: _onItemTapped,
        ),
        floatingActionButton:
            _tabs[_selectedIndex]['actionButton']?.call(context),
        floatingActionButtonLocation: FloatingActionButtonLocation.endDocked);
  }

  Future<void> saveAccessories(List<Accessory> accessories) async {
    var accessoryRegistry =
        Provider.of<AccessoryRegistry>(context, listen: false);
    await accessoryRegistry.saveOrderUpdates(accessories);
  }
}
