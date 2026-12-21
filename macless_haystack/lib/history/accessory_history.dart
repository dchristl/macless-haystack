import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:logger/logger.dart';
import 'package:macless_haystack/accessory/accessory_icon.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:latlong2/latlong.dart';
import 'package:macless_haystack/history/days_selection_slider.dart';
import 'package:macless_haystack/history/location_popup.dart';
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

  bool showPopup = false;
  LocationHistoryEntry? popupEntry;
  Future<Placemark?>? popupAddress;

  int numberOfDays = 7;
  bool isLineLayerVisible = true;
  bool isPointLayerVisible = true;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    DateTime latest = widget.accessory.latestHistoryEntry();
    numberOfDays =
        min(DateTime.now().difference(latest).inDays + 1, numberOfDays);
  }

  @override
  Widget build(BuildContext context) {
    List<LocationHistoryEntry> filteredEntries = filterHistoryEntries();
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
          strokeWidth: 4,
          color: widget.accessory.color,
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
                          showPopup = false;
                          popupEntry = null;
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
                        markers: filteredEntries.asMap().entries.map((item) {
                          final index = item.key;
                          final entry = item.value;
                          final iconSize = calculateSize(entry);
                          // AccessoryIcon also adds padding and a border, so its
                          // rendered size is 1.5 times the icon size.
                          final markerSize = iconSize * 1.5;
                          final isLatest = index == filteredEntries.length - 1;
                          final isOldest =
                              index == 0 && filteredEntries.length > 1;
                          final markerColor = entry == popupEntry
                              ? Colors.red
                              : isOldest
                                  ? _complementaryColor(widget.accessory.color)
                                  : widget.accessory.color;
                          return Marker(
                            point: entry.location,
                            width: markerSize,
                            height: markerSize,
                            alignment: Alignment.center,
                            child: Center(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    showPopup = true;
                                    popupEntry = entry;
                                    popupAddress = widget
                                            .accessory.locationModel
                                            ?.getAddress(entry.location) ??
                                        Future.value(null);
                                  });
                                },
                                child: Visibility(
                                  visible: isPointLayerVisible,
                                  maintainSize: true,
                                  maintainAnimation: true,
                                  maintainState: true,
                                  child: AccessoryIcon(
                                    icon: widget.accessory.icon,
                                    color: markerColor,
                                    iconColor: entry == popupEntry ||
                                            isLatest ||
                                            isOldest
                                        ? markerColor
                                        : null,
                                    size: iconSize,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      // Displays the tooltip if active
                      MarkerLayer(
                        markers: [
                          if (showPopup)
                            LocationPopup(
                                location: popupEntry!.location,
                                time: popupEntry!.start,
                                end: popupEntry!.end,
                                ctx: context,
                                address: popupAddress ?? Future.value(null),
                                geocodingEnabled: widget.accessory.locationModel
                                        ?.geocodingEnabled ??
                                    false),
                        ],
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
                              showPopup = false;
                              popupEntry = null;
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
                              showPopup = false;
                              popupEntry = null;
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
                    showPopup = false;
                    popupEntry = null;
                    numberOfDays = newValue.toInt();
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      mapReady();
                    });
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  double calculateSize(LocationHistoryEntry entry) {
    //Point gets larger every 6 hours
    var d = (entry.end.difference(entry.start).inHours / 6).floor() + 1;
    return min(d * 10, 40); // 4 steps is enough
  }

  Color _complementaryColor(Color color) {
    final hsl = HSLColor.fromColor(color);
    if (hsl.saturation < 0.01) {
      return color.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    }
    return hsl.withHue((hsl.hue + 180) % 360).toColor();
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
