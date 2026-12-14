import 'package:material_ui/material_ui.dart';
import 'package:macless_haystack/dashboard/dashboard.dart';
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
  await Settings.init();
  await initializeDateFormatting();
  final userPreferences = await UserPreferences.create();
  final locationModel = LocationModel();
  final accessoryRegistry = AccessoryRegistry(locationModel: locationModel);
  await accessoryRegistry.loadAccessories();
  runApp(MyApp(
    userPreferences: userPreferences,
    accessoryRegistry: accessoryRegistry,
    locationModel: locationModel,
  ));
}

class MyApp extends StatelessWidget {
  final UserPreferences userPreferences;
  final AccessoryRegistry accessoryRegistry;
  final LocationModel locationModel;

  const MyApp({
    super.key,
    required this.userPreferences,
    required this.accessoryRegistry,
    required this.locationModel,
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
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(primarySwatch: Colors.blue),
        darkTheme: ThemeData.dark(),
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
