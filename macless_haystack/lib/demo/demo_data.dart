import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import 'package:macless_haystack/accessory/accessory_battery.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:macless_haystack/findMy/find_my_controller.dart';
import 'package:macless_haystack/location/location_model.dart';

const isDemoMode = bool.fromEnvironment('MACLESS_DEMO');

/// Describes one deterministic accessory fixture used for screenshots and tests.
///
/// Demo private keys are intentionally fixed so the same public-key identifiers
/// and history can be recreated on every run.
class DemoAccessorySpec {
  final String id;
  final String name;
  final String privateKey;
  final String icon;
  final Color color;
  final bool isActive;
  final AccessoryBatteryStatus batteryStatus;
  final List<LocationHistoryEntry> history;

  const DemoAccessorySpec({
    required this.id,
    required this.name,
    required this.privateKey,
    required this.icon,
    required this.color,
    required this.isActive,
    required this.batteryStatus,
    required this.history,
  });

  LatLng get lastLocation => history.last.location;
  DateTime get datePublished => history.last.end;
}

/// Provides deterministic test accessories and location history.
///
/// The demo is enabled with `MACLESS_DEMO=true`. Locale and theme can be
/// selected with `MACLESS_DEMO_LOCALE=de|en` and
/// `MACLESS_DEMO_THEME=light|dark`.
class DemoData {
  /// The four accessories included in demo sessions.
  static final specs = <DemoAccessorySpec>[
    DemoAccessorySpec(
      id: 'demo-1',
      name: 'San Francisco Backpack',
      privateKey: 'AQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQ==',
      icon: 'briefcase.fill',
      color: Color(0xFF1976D2),
      isActive: true,
      batteryStatus: AccessoryBatteryStatus.ok,
      history: [
        LocationHistoryEntry(
          LatLng(37.7749, -122.4194),
          DateTime(2026, 11, 28, 8),
          DateTime(2026, 11, 28, 18),
        ),
        LocationHistoryEntry(
          LatLng(37.3382, -121.8863),
          DateTime(2026, 12, 2, 9),
          DateTime(2026, 12, 2, 17),
        ),
        LocationHistoryEntry(
          LatLng(37.7749, -122.4194),
          DateTime(2026, 12, 10, 7),
          DateTime(2026, 12, 10, 19),
        ),
      ],
    ),
    DemoAccessorySpec(
      id: 'demo-2',
      name: 'New York Keys',
      privateKey: 'AgICAgICAgICAgICAgICAgICAgICAgICAgICAg==',
      icon: 'key.fill',
      color: Color(0xFFE65100),
      isActive: true,
      batteryStatus: AccessoryBatteryStatus.medium,
      history: [
        LocationHistoryEntry(
          LatLng(40.7128, -74.0060),
          DateTime(2026, 11, 25, 10),
          DateTime(2026, 11, 25, 20),
        ),
        LocationHistoryEntry(
          LatLng(40.7580, -73.9855),
          DateTime(2026, 12, 4, 8),
          DateTime(2026, 12, 4, 22),
        ),
        LocationHistoryEntry(
          LatLng(40.7128, -74.0060),
          DateTime(2026, 12, 11, 9),
          DateTime(2026, 12, 11, 21),
        ),
      ],
    ),
    DemoAccessorySpec(
      id: 'demo-3',
      name: 'Austin Bike',
      privateKey: 'AwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAwMDAw==',
      icon: 'bicycle',
      color: Color(0xFF2E7D32),
      isActive: true,
      batteryStatus: AccessoryBatteryStatus.low,
      history: [
        LocationHistoryEntry(
          LatLng(30.2672, -97.7431),
          DateTime(2026, 11, 29, 7),
          DateTime(2026, 11, 29, 16),
        ),
        LocationHistoryEntry(
          LatLng(30.2849, -97.7341),
          DateTime(2026, 12, 6, 8),
          DateTime(2026, 12, 6, 18),
        ),
        LocationHistoryEntry(
          LatLng(30.2672, -97.7431),
          DateTime(2026, 12, 12, 6),
          DateTime(2026, 12, 12, 15),
        ),
      ],
    ),
    DemoAccessorySpec(
      id: 'demo-4',
      name: 'Seattle Camera',
      privateKey: 'BAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBA==',
      icon: 'camera.fill',
      color: Color(0xFF6A1B9A),
      isActive: false,
      batteryStatus: AccessoryBatteryStatus.unknown,
      history: [
        LocationHistoryEntry(
          LatLng(47.6062, -122.3321),
          DateTime(2026, 11, 27, 11),
          DateTime(2026, 11, 27, 18),
        ),
        LocationHistoryEntry(
          LatLng(47.6205, -122.3493),
          DateTime(2026, 12, 3, 10),
          DateTime(2026, 12, 3, 16),
        ),
        LocationHistoryEntry(
          LatLng(47.6062, -122.3321),
          DateTime(2026, 12, 9, 12),
          DateTime(2026, 12, 9, 17),
        ),
      ],
    ),
  ];

  /// Imports demo keys and creates the in-memory accessory registry entries.
  static Future<List<Accessory>> createAccessories(
      LocationModel locationModel) async {
    final accessories = <Accessory>[];
    for (final spec in specs) {
      final keyPair = await FindMyController.importKeyPair(spec.privateKey);
      final history = historyFor(spec);
      accessories.add(
        Accessory(
          id: spec.id,
          name: spec.name,
          hashedPublicKey: keyPair.hashedPublicKey,
          datePublished: history.last.end,
          isActive: spec.isActive,
          lastLocation: history.last.location,
          icon: spec.icon,
          color: spec.color,
          additionalKeys: const [],
          hashesWithTS: const {},
          lastBatteryStatus: spec.batteryStatus,
          locationHistory: history,
          locationModel: locationModel,
        ),
      );
    }
    return accessories;
  }

  /// Builds the complete deterministic history for [spec].
  ///
  /// Each fixture gets twenty recent reports spread across nearby locations.
  /// A few reports represent longer stays so marker sizes and durations vary.
  static List<LocationHistoryEntry> historyFor(DemoAccessorySpec spec) {
    final history = spec.history
        .map(
          (entry) => LocationHistoryEntry(
            entry.location,
            entry.start,
            entry.end,
          ),
        )
        .toList();
    final generatedLocations = switch (spec.id) {
      'demo-1' => const [
          LatLng(37.7749, -122.4194),
          LatLng(37.7879, -122.4074),
          LatLng(37.7599, -122.4148),
          LatLng(37.8024, -122.4058),
          LatLng(37.7694, -122.4862),
          LatLng(37.7596, -122.4350),
          LatLng(37.7813, -122.4167),
          LatLng(37.7955, -122.3937),
          LatLng(37.7489, -122.4156),
        ],
      'demo-2' => const [
          LatLng(40.7128, -74.0060),
          LatLng(40.7580, -73.9855),
          LatLng(40.7061, -74.0087),
          LatLng(40.7308, -73.9973),
          LatLng(40.7527, -73.9772),
          LatLng(40.7214, -73.9990),
          LatLng(40.7829, -73.9654),
          LatLng(40.6892, -74.0445),
          LatLng(40.7411, -73.9897),
        ],
      'demo-3' => const [
          LatLng(30.2672, -97.7431),
          LatLng(30.2849, -97.7341),
          LatLng(30.2500, -97.7500),
          LatLng(30.2711, -97.7526),
          LatLng(30.2600, -97.7390),
          LatLng(30.2940, -97.7410),
          LatLng(30.2420, -97.7690),
          LatLng(30.2780, -97.7210),
          LatLng(30.2550, -97.7270),
        ],
      _ => const [
          LatLng(47.6062, -122.3321),
          LatLng(47.6205, -122.3493),
          LatLng(47.6095, -122.3422),
          LatLng(47.6301, -122.3425),
          LatLng(47.5988, -122.3340),
          LatLng(47.6129, -122.3450),
          LatLng(47.6253, -122.3222),
          LatLng(47.5810, -122.3160),
          LatLng(47.6687, -122.3860),
        ],
    };
    final latestStart = DateTime.now().subtract(const Duration(days: 6));
    const longerStays = <int, int>{2: 7, 7: 10, 14: 6, 18: 8};
    for (var index = 0; index < 20; index++) {
      final location = generatedLocations[index % generatedLocations.length];
      final start = latestStart.subtract(Duration(hours: 19 - index));
      final stayHours = longerStays[index] ?? 1;
      history.add(
        LocationHistoryEntry(
          location,
          start,
          start.add(Duration(hours: stayHours)),
        ),
      );
    }
    history.sort((a, b) => a.start.compareTo(b.start));
    return history;
  }
}
