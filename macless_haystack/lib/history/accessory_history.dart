import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:logger/logger.dart';
import 'package:macless_haystack/accessory/accessory_icon.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:macless_haystack/demo/demo_data.dart';
import 'package:latlong2/latlong.dart';
import 'package:macless_haystack/history/days_selection_slider.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

import 'dart:math';

class AccessoryHistory extends StatefulWidget {
  final Accessory accessory;

  /// Shows previous locations of a specific [accessory] on a map.
  /// The locations are connected by a chronological line.
  /// The number of days to go back can be adjusted with a slider.
  const AccessoryHistory({
    super.key,
    required this.accessory,
  });

  @override
  State<StatefulWidget> createState() {
    return _AccessoryHistoryState();
  }
}

class _AccessoryHistoryState extends State<AccessoryHistory> {
  late MapController _mapController;

  LocationHistoryEntry? selectedEntry;
  final Map<LocationHistoryEntry, Future<Placemark?>> _historyAddresses = {};

  int numberOfDays = 7;
  bool isLineLayerVisible = true;
  bool isPointLayerVisible = true;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    DateTime latest = widget.accessory.latestHistoryEntry();
    numberOfDays = isDemoMode
        ? 7
        : min(DateTime.now().difference(latest).inDays + 1, numberOfDays);
  }

  @override
  Widget build(BuildContext context) {
    List<LocationHistoryEntry> filteredEntries = filterHistoryEntries();
    final markerEntries =
        filteredEntries.where((entry) => entry != selectedEntry).toList();
    if (selectedEntry != null && filteredEntries.contains(selectedEntry)) {
      markerEntries.add(selectedEntry!);
    }
    final l10n = AppLocalizations.of(context);
    List<Polyline> polylines = [];

    for (int i = 0; i < filteredEntries.length - 1; i++) {
      var entry = filteredEntries[i];
      var nextEntry = filteredEntries[i + 1];
      List<LatLng> points = [];
      points.add(entry.location);
      points.add(nextEntry.location);

      if (isLineLayerVisible) {
        polylines.add(Polyline(
          points: points,
          strokeWidth: 2,
          color: widget.accessory.color.withValues(alpha: 0.72),
          pattern: const StrokePattern.dotted(spacingFactor: 2.2),
        ));
      }
    }
    // Filter for the locations after the specified cutoff date (now - number of days)
    var visibility = [isLineLayerVisible, isPointLayerVisible];
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AppLocalizations.of(context).historyReports(
                  widget.accessory.name, filteredEntries.length),
            )),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Flexible(
              flex: 3,
              fit: FlexFit.tight,
              child: Stack(
                children: [
                  FlutterMap(
                    key: ValueKey(MediaQuery.of(context).orientation),
                    mapController: _mapController,
                    options: MapOptions(
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      initialCenter: const LatLng(51.1657, 10.4515),
                      maxZoom: 18.0,
                      minZoom: 2.0,
                      initialZoom: 13.0,
                      onMapReady: mapReadyInit,
                      interactionOptions: const InteractionOptions(
                          enableMultiFingerGestureRace: true,
                          flags: InteractiveFlag.pinchZoom |
                              InteractiveFlag.drag |
                              InteractiveFlag.doubleTapZoom |
                              InteractiveFlag.scrollWheelZoom |
                              InteractiveFlag.flingAnimation |
                              InteractiveFlag.pinchMove |
                              InteractiveFlag.pinchZoom),
                      onTap: (_, __) {
                        setState(() {
                          selectedEntry = null;
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                          tileProvider: NetworkTileProvider(),
                          urlTemplate:
                              'https://tile.openstreetmap.de/{z}/{x}/{y}.png',
                          userAgentPackageName: 'de.dchristl.headlesshaystack',
                          tileBuilder: (context, child, tile) {
                            var isDark = (Theme.of(context).brightness ==
                                Brightness.dark);
                            return isDark
                                ? ColorFiltered(
                                    colorFilter: const ColorFilter.matrix([
                                      -1,
                                      0,
                                      0,
                                      0,
                                      255,
                                      0,
                                      -1,
                                      0,
                                      0,
                                      255,
                                      0,
                                      0,
                                      -1,
                                      0,
                                      255,
                                      0,
                                      0,
                                      0,
                                      1,
                                      0,
                                    ]),
                                    child: child,
                                  )
                                : child;
                          }),
                      // The line connecting the locations chronologically
                      PolylineLayer(
                        polylines: polylines,
                      ),
                      // The markers for the historic locations
                      MarkerLayer(
                        markers: markerEntries.map((entry) {
                          final isSelected = entry == selectedEntry;
                          const iconSize = 24.0;
                          const markerSize = iconSize * 1.5;
                          return Marker(
                            point: entry.location,
                            width: markerSize,
                            height: markerSize,
                            alignment: Alignment.center,
                            child: Center(
                              child: GestureDetector(
                                onTap: () {
                                  _selectHistoryEntry(entry);
                                },
                                child: Visibility(
                                  visible: isPointLayerVisible,
                                  maintainSize: true,
                                  maintainAnimation: true,
                                  maintainState: true,
                                  child: AccessoryIcon(
                                    icon: widget.accessory.icon,
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : widget.accessory.color,
                                    size: iconSize,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FloatingActionButton.small(
                          heroTag: null,
                          onPressed: () {
                            setState(() {
                              isLineLayerVisible = !isLineLayerVisible;
                              visibility[0] = isLineLayerVisible;
                              selectedEntry = null;
                            });
                          },
                          child: const Icon(Icons.timeline),
                        ),
                        const SizedBox(height: 8),
                        FloatingActionButton.small(
                          heroTag: null,
                          onPressed: () {
                            setState(() {
                              isPointLayerVisible = !isPointLayerVisible;
                              visibility[1] = isPointLayerVisible;
                              selectedEntry = null;
                            });
                          },
                          child: const Icon(Icons.scatter_plot_rounded),
                        ),
                        const SizedBox(height: 8),
                        Semantics(
                          button: true,
                          label: l10n.fitAllHistoryLocationsOnMap,
                          child: FloatingActionButton.small(
                            heroTag: null,
                            tooltip: l10n.fitAllHistoryLocations,
                            onPressed: mapReady,
                            child: const Icon(Icons.zoom_out_map),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              flex: 1,
              fit: FlexFit.tight,
              child: DaysSelectionSlider(
                numberOfDays: numberOfDays.toDouble(),
                onChanged: (double newValue) {
                  setState(() {
                    selectedEntry = null;
                    numberOfDays = newValue.toInt();
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      mapReady();
                    });
                  });
                },
              ),
            ),
            Expanded(
              flex: 2,
              child: _historyTable(context, filteredEntries),
            ),
          ],
        ),
      ),
    );
  }

  Widget _historyTable(
      BuildContext context, List<LocationHistoryEntry> entries) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            '${l10n.history} · ${entries.length}',
            style: theme.textTheme.titleSmall,
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final selected = entry == selectedEntry;
              final duration = entry.end.difference(entry.start);
              final durationLabel = duration.inHours > 0
                  ? '${duration.inHours} h ${duration.inMinutes.remainder(60).toString().padLeft(2, '0')} min'
                  : '${duration.inMinutes} min';
              final materialLocalizations = MaterialLocalizations.of(context);
              final startDate =
                  materialLocalizations.formatShortDate(entry.start);
              final endDate = materialLocalizations.formatShortDate(entry.end);
              final startTime = materialLocalizations.formatTimeOfDay(
                TimeOfDay.fromDateTime(entry.start),
              );
              final endTime = materialLocalizations.formatTimeOfDay(
                TimeOfDay.fromDateTime(entry.end),
              );
              final when = startDate == endDate
                  ? '$startDate · $startTime ${l10n.until} $endTime'
                  : '$startDate $startTime ${l10n.until} $endDate $endTime';
              return Card(
                margin: EdgeInsets.zero,
                color: selected ? theme.colorScheme.secondaryContainer : null,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _selectHistoryEntry(entry),
                  child: ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -1),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: widget.accessory.color.withValues(
                        alpha: selected ? 0.22 : 0.12,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: widget.accessory.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    title: FutureBuilder<Placemark?>(
                      future:
                          widget.accessory.locationModel?.geocodingEnabled ==
                                  true
                              ? _addressFor(entry)
                              : null,
                      builder: (context, snapshot) => Text(
                        snapshot.data == null
                            ? _coordinatesFor(entry)
                            : _formatAddress(snapshot.data!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    subtitle: Text(when, style: theme.textTheme.bodySmall),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        durationLabel,
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _selectHistoryEntry(LocationHistoryEntry entry) {
    setState(() {
      selectedEntry = entry;
    });
  }

  Future<Placemark?> _addressFor(LocationHistoryEntry entry) {
    return _historyAddresses.putIfAbsent(
      entry,
      () =>
          widget.accessory.locationModel?.getAddress(entry.location) ??
          Future.value(null),
    );
  }

  String _coordinatesFor(LocationHistoryEntry entry) =>
      '${entry.location.latitude.toStringAsFixed(4)}, '
      '${entry.location.longitude.toStringAsFixed(4)}';

  String _formatAddress(Placemark place) {
    final parts = <String>[];
    void add(String? value) {
      final trimmed = value?.trim();
      if (trimmed != null &&
          trimmed.isNotEmpty &&
          !parts.any((part) => part.toLowerCase() == trimmed.toLowerCase())) {
        parts.add(trimmed);
      }
    }

    add(place.name);
    final street = [place.subThoroughfare, place.thoroughfare]
        .where((part) => part != null && part.trim().isNotEmpty)
        .join(' ');
    add(street);
    add(place.subLocality);
    add(place.postalCode);
    add(place.locality);
    add(place.subAdministrativeArea);
    add(place.administrativeArea);
    add(place.country);
    return parts.join(', ');
  }

  void mapReady() {
    List<LocationHistoryEntry> filteredEntries = filterHistoryEntries();
    if (filteredEntries.isNotEmpty) {
      var historicLocations =
          filteredEntries.map((entry) => entry.location).toList();
      var bounds = LatLngBounds.fromPoints(historicLocations);
      _mapController.fitCamera(CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(64),
      ));
    }
  }

  void mapReadyInit() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      mapReady();
    });
  }

  List<LocationHistoryEntry> filterHistoryEntries() {
    var now = DateTime.now();
    var filteredEntries = widget.accessory
        .getSortedLocationHistory()
        .where(
          (element) => element.end.isAfter(
            now.subtract(Duration(days: numberOfDays.round())),
          ),
        )
        .toList();
    return filteredEntries;
  }

  var logger = Logger(
    printer: PrettyPrinter(methodCount: 0),
  );
}
