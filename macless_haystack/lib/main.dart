import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:macless_haystack/dashboard/dashboard.dart';
import 'package:macless_haystack/demo/demo_data.dart';
import 'package:provider/provider.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/location/location_model.dart';
import 'package:macless_haystack/preferences/user_preferences_model.dart';
import 'package:macless_haystack/splashscreen.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Logger.level = kDebugMode ? Level.debug : Level.info;
  await Settings.init();
  await initializeDateFormatting();
  final userPreferences = await UserPreferences.create();
  final locationModel = LocationModel(
    geocodingEnabled: Settings.getValue<bool>(
          geocodingEnabledKey,
          defaultValue: false,
        ) ??
        false,
  );
  final accessoryRegistry = AccessoryRegistry(locationModel: locationModel);
  await accessoryRegistry.loadAccessories();
  if (isDemoMode) {
    accessoryRegistry
        .setDemoAccessories(await DemoData.createAccessories(locationModel));
  }
  runApp(MyApp(
    userPreferences: userPreferences,
    accessoryRegistry: accessoryRegistry,
    locationModel: locationModel,
    locale: _demoLocale,
    themeMode: _demoThemeMode,
  ));
}

const _demoLocaleName =
    String.fromEnvironment('MACLESS_DEMO_LOCALE', defaultValue: '');
const _demoThemeName =
    String.fromEnvironment('MACLESS_DEMO_THEME', defaultValue: '');

Locale? get _demoLocale {
  if (!isDemoMode) {
    return null;
  }
  switch (_demoLocaleName) {
    case 'de':
      return const Locale('de');
    case 'en':
      return const Locale('en');
    default:
      return null;
  }
}

ThemeMode get _demoThemeMode {
  if (!isDemoMode) {
    return ThemeMode.system;
  }
  switch (_demoThemeName) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

class MyApp extends StatelessWidget {
  final UserPreferences userPreferences;
  final AccessoryRegistry accessoryRegistry;
  final LocationModel locationModel;
  final Locale? locale;
  final ThemeMode themeMode;

  const MyApp({
    super.key,
    required this.userPreferences,
    required this.accessoryRegistry,
    required this.locationModel,
    this.locale,
    this.themeMode = ThemeMode.system,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: accessoryRegistry),
        ChangeNotifierProvider.value(value: userPreferences),
        ChangeNotifierProvider.value(value: locationModel),
      ],
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeListResolutionCallback: (locales, supportedLocales) {
          for (final locale in locales ?? const <Locale>[]) {
            for (final supportedLocale in supportedLocales) {
              if (supportedLocale.languageCode == locale.languageCode) {
                return supportedLocale;
              }
            }
          }
          return const Locale('en');
        },
        locale: locale,
        theme: ThemeData(primarySwatch: Colors.blue),
        darkTheme: ThemeData.dark(),
        themeMode: themeMode,
        home: const AppLayout(),
      ),
    );
  }
}

class AppLayout extends StatefulWidget {
  const AppLayout({super.key});

  @override
  State<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends State<AppLayout> {
  @override
  void didChangeDependencies() {
    // Precache logo for faster load times (e.g. on the splash screen)
    precacheImage(const AssetImage('assets/OpenHaystackIcon.png'), context);
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final accessoryRegistry = context.watch<AccessoryRegistry>();
    if (accessoryRegistry.storageError != null) {
      return Center(
        child: Text(AppLocalizations.of(context).couldNotLoadAccessories),
      );
    }
    if (accessoryRegistry.loading) {
      return const Splashscreen();
    }

    return const Dashboard();
  }
}
