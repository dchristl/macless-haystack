import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:macless_haystack/accessory/accessory_icon.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';
import 'package:macless_haystack/location/location_model.dart';
import 'package:provider/provider.dart';

class AccessoryMap extends StatefulWidget {
  final MapController? mapController;
  final ValueChanged<Accessory>? onAccessorySelected;
  final Accessory? selectedAccessory;

  /// Displays a map with all accessories at their latest position.
  const AccessoryMap({
    super.key,
    this.mapController,
    this.onAccessorySelected,
    this.selectedAccessory,
  });

  @override
  State<StatefulWidget> createState() {
    return _AccessoryMapState();
  }
}

class _AccessoryMapState extends State<AccessoryMap> {
  late MapController _mapController;
  bool _hasUserInteracted = false;
  void Function()? cancelLocationUpdates;
  void Function()? cancelAccessoryUpdates;

  @override
  void initState() {
    super.initState();
    _mapController = widget.mapController ?? MapController();

    var accessoryRegistry =
        Provider.of<AccessoryRegistry>(context, listen: false);
    var locationModel = Provider.of<LocationModel>(context, listen: false);

    // Resize map to fit all accessories at initial location
    fitToContent(accessoryRegistry.accessories, locationModel.here);

    // Fit map if first location is known
    void listener() {
      // Only use the first location, cancel further updates
      cancelLocationUpdates?.call();
      fitToContent(accessoryRegistry.accessories, locationModel.here);
    }

    locationModel.addListener(listener);
    cancelLocationUpdates = () => locationModel.removeListener(listener);

    // Fit map once when the first accessory locations are loaded
    void accessoryListener() {
      if (accessoryRegistry.accessories
          .any((accessory) => accessory.lastLocation != null)) {
        cancelAccessoryUpdates?.call();
        fitToContent(accessoryRegistry.accessories, locationModel.here);
      }
    }

    accessoryRegistry.addListener(accessoryListener);
    cancelAccessoryUpdates =
        () => accessoryRegistry.removeListener(accessoryListener);
  }

  @override
  void dispose() {
    super.dispose();

    cancelLocationUpdates?.call();
    cancelAccessoryUpdates?.call();
  }

  void fitToContent(List<Accessory> accessories, LatLng? hereLocation,
      {bool delayed = true, bool force = false}) async {
    if (delayed) {
      // Delay to prevent race conditions
      await Future.delayed(const Duration(milliseconds: 500));
    }
    if (_hasUserInteracted && !force) {
      return;
    }

    List<LatLng> points = [];
    if (hereLocation != null) {
      _mapController
        ..move(hereLocation, _mapController.camera.zoom)
        ..move(
            _mapController.camera.center, _mapController.camera.zoom + 0.00001);
      points = [hereLocation];
    }

    List<LatLng> accessoryPoints = accessories
        .where((accessory) => accessory.isActive)
        .where((accessory) => accessory.lastLocation != null)
        .map((accessory) => accessory.lastLocation!)
        .toList();
    if (accessoryPoints.isNotEmpty) {
      _mapController.fitCamera(CameraFit.bounds(
          bounds: LatLngBounds.fromPoints([...points, ...accessoryPoints]),
          padding: const EdgeInsets.all(64)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AccessoryRegistry, LocationModel>(builder:
        (BuildContext context, AccessoryRegistry accessoryRegistry,
            LocationModel locationModel, Widget? child) {
      var accessories = accessoryRegistry.accessories;
      final l10n = AppLocalizations.of(context);

      final map = FlutterMap(
        mapController: _mapController,
        options: MapOptions(
            initialCenter: locationModel.here ?? const LatLng(51.1657, 10.4515),
            maxZoom: 18.0,
            minZoom: 2.0,
            initialZoom: 13.0,
            backgroundColor: Theme.of(context).colorScheme.surface,
            onPositionChanged: (_, hasGesture) {
              if (hasGesture) {
                _hasUserInteracted = true;
              }
            },
            interactionOptions: const InteractionOptions(
                enableMultiFingerGestureRace: true,
                flags: InteractiveFlag.pinchZoom |
                    InteractiveFlag.drag |
                    InteractiveFlag.doubleTapZoom |
                    InteractiveFlag.scrollWheelZoom |
                    InteractiveFlag.flingAnimation |
                    InteractiveFlag.pinchMove |
                    InteractiveFlag.pinchZoom)),
        children: [
          TileLayer(
            tileProvider: NetworkTileProvider(),
            tileBuilder: (context, child, tile) {
              var isDark = (Theme.of(context).brightness == Brightness.dark);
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
            },
            urlTemplate: "https://tile.openstreetmap.de/{z}/{x}/{y}.png",
            userAgentPackageName: 'de.dchristl.headlesshaystack',
          ),
          ExpandableAttributionLayer(
            expandedBuilder: (context) =>
                const Text('© OpenStreetMap contributors'),
          ),
          MarkerLayer(
            markers: [
              ...accessories
                  .where((accessory) => accessory.isActive)
                  .where((accessory) => accessory.lastLocation != null)
                  .map((accessory) => Marker(
                        key: ValueKey(accessory.id),
                        rotate: true,
                        width: 50,
                        height: 50,
                        point: accessory.lastLocation!,
                        child: Semantics(
                          button: true,
                          label: l10n.showAccessory(accessory.name),
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              widget.onAccessorySelected?.call(accessory);
                            },
                            child: AccessoryIcon(
                              icon: accessory.icon,
                              color:
                                  accessory.id == widget.selectedAccessory?.id
                                      ? Theme.of(context).colorScheme.primary
                                      : accessory.color,
                            ),
                          ),
                        ),
                      )),
            ],
          ),
          MarkerLayer(markers: [
            if (locationModel.here != null)
              Marker(
                width: 25.0,
                height: 25.0,
                point: locationModel.here!,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(5),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).tabBarTheme.indicatorColor ??
                              Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ]),
        ],
      );

      return Stack(
        children: [
          map,
          if (!accessoryRegistry.loading &&
              accessories.any((accessory) => accessory.isActive) &&
              !accessories.any((accessory) =>
                  accessory.isActive && accessory.lastLocation != null))
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_off,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.noLocationData,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Semantics(
              button: true,
              label: l10n.fitAllAccessoriesOnMap,
              child: FloatingActionButton.small(
                heroTag: null,
                tooltip: l10n.fitAllAccessories,
                onPressed: () => fitToContent(accessories, locationModel.here,
                    delayed: false, force: true),
                child: const Icon(Icons.zoom_out_map),
              ),
            ),
          ),
        ],
      );
    });
  }
}
