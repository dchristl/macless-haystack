import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:macless_haystack/accessory/accessory_list_item.dart';
import 'package:macless_haystack/accessory/accessory_list_item_placeholder.dart';
import 'package:macless_haystack/accessory/accessory_detail.dart';
import 'package:macless_haystack/accessory/accessory_registry.dart';
import 'package:macless_haystack/accessory/no_accessories.dart';
import 'package:macless_haystack/history/accessory_history.dart';
import 'package:macless_haystack/location/location_model.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

import '../callbacks.dart';
import 'accessory_model.dart';

Uri _createMapUri(double latitude, double longitude, String label) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$latitude,$longitude',
    });
  }

  return Uri(
    scheme: 'geo',
    host: 'ul',
    queryParameters: {'q': '$latitude,$longitude($label)'},
  );
}

class AccessoryList extends StatefulWidget {
  final LoadLocationUpdatesCallback loadLocationUpdates;
  final SaveOrderUpdatesCallback saveOrderUpdatesCallback;
  final void Function(LatLng point)? centerOnPoint;
  final Accessory? selectedAccessory;
  final ValueChanged<Accessory>? onAccessorySelected;

  /// Display a location overview all accessories in a concise list form.
  ///
  /// For each accessory the name and last known locaiton information is shown.
  /// Uses the accessories in the [AccessoryRegistry].
  const AccessoryList({
    super.key,
    required this.loadLocationUpdates,
    this.centerOnPoint,
    required this.saveOrderUpdatesCallback,
    this.selectedAccessory,
    this.onAccessorySelected,
  });

  @override
  State<StatefulWidget> createState() {
    return _AccessoryListState();
  }
}

class _AccessoryListState extends State<AccessoryList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AccessoryRegistry, LocationModel>(
      builder: (context, accessoryRegistry, locationModel, child) {
        var accessories = [
          ...accessoryRegistry.accessories
              .where((accessory) => accessory.isActive),
          ...accessoryRegistry.accessories
              .where((accessory) => !accessory.isActive),
        ];

        // Show placeholder while accessories are loading
        if (accessoryRegistry.loading) {
          return LayoutBuilder(builder: (context, constraints) {
            // Show as many accessory placeholder fitting into the vertical space.
            // Minimum one, maximum 6 placeholders
            var nrOfEntries =
                min(max((constraints.maxHeight / 64).floor(), 1), 6);
            List<Widget> placeholderList = [];
            for (int i = 0; i < nrOfEntries; i++) {
              placeholderList.add(const AccessoryListItemPlaceholder());
            }
            return Scrollbar(
              controller: _scrollController,
              child: ListView(
                controller: _scrollController,
                children: placeholderList,
              ),
            );
          });
        }

        if (accessories.isEmpty) {
          return const NoAccessoriesPlaceholder();
        }
        // Use pull to refresh method
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.swipe,
                    size: 18,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context).swipeForActions,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SlidableAutoCloseBehavior(
                child: Scrollbar(
                  controller: _scrollController,
                  child: ReorderableListView(
                    scrollController: _scrollController,
                    buildDefaultDragHandles: false,
                    onReorderItem: (int oldIndex, int newIndex) {
                      List<Accessory> copiedList = List.from(accessories);
                      final accessory = copiedList.removeAt(oldIndex);
                      copiedList.insert(newIndex, accessory);
                      setState(() {
                        widget.saveOrderUpdatesCallback(copiedList);
                      });
                    },
                    children: accessories.asMap().entries.map((entry) {
                      final index = entry.key;
                      final accessory = entry.value;
                      final actionColor = Theme.of(context).colorScheme.primary;
                      final actionForegroundColor =
                          Theme.of(context).colorScheme.onPrimary;
                      // Calculate distance from users devices location
                      Widget? trailing;
                      if (locationModel.here != null &&
                          accessory.lastLocation != null) {
                        const Distance distance = Distance();
                        final double km = distance.as(LengthUnit.Kilometer,
                            locationModel.here!, accessory.lastLocation!);
                        trailing = Text(
                          AppLocalizations.of(context)
                              .distanceKilometers(km.toStringAsFixed(1)),
                        );
                      }
                      // Get human readable location
                      return Slidable(
                        key: ValueKey(accessory),
                        startActionPane: ActionPane(
                          key: ValueKey(accessory),
                          motion: const ScrollMotion(),
                          dragDismissible: false,
                          children: [
                            SlidableAction(
                              onPressed: (context) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AccessoryDetail(
                                      accessory: accessory,
                                    ),
                                  ),
                                );
                              },
                              backgroundColor: actionColor,
                              foregroundColor: actionForegroundColor,
                              icon: Icons.edit,
                              label: AppLocalizations.of(context).editAccessory,
                            ),
                            if (accessory.isActive)
                              SlidableAction(
                                onPressed: (context) async {
                                  await widget.loadLocationUpdates(accessory);
                                },
                                backgroundColor: actionColor,
                                foregroundColor: actionForegroundColor,
                                icon: Icons.refresh,
                                label: AppLocalizations.of(context).refresh,
                              ),
                          ],
                        ),
                        endActionPane: ActionPane(
                          motion: const DrawerMotion(),
                          children: [
                            if (accessory.isActive)
                              SlidableAction(
                                onPressed: (context) async {
                                  if (accessory.lastLocation != null &&
                                      accessory.isActive) {
                                    var loc = accessory.lastLocation!;
                                    await launchUrl(
                                      _createMapUri(
                                        loc.latitude,
                                        loc.longitude,
                                        accessory.name,
                                      ),
                                      mode: LaunchMode.externalApplication,
                                    );
                                  }
                                },
                                backgroundColor: actionColor,
                                foregroundColor: actionForegroundColor,
                                icon: Icons.directions,
                                label: AppLocalizations.of(context).navigate,
                              ),
                            if (accessory.isActive)
                              SlidableAction(
                                onPressed: (context) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => AccessoryHistory(
                                              accessory: accessory,
                                            )),
                                  );
                                },
                                backgroundColor: actionColor,
                                foregroundColor: actionForegroundColor,
                                icon: Icons.history,
                                label: AppLocalizations.of(context).history,
                              ),
                            if (!accessory.isActive)
                              SlidableAction(
                                onPressed: (context) async {
                                  var accessoryRegistry =
                                      Provider.of<AccessoryRegistry>(context,
                                          listen: false);
                                  var newAccessory = accessory.clone();
                                  newAccessory.isActive = true;
                                  await accessoryRegistry.editAccessory(
                                      accessory, newAccessory);
                                },
                                backgroundColor: actionColor,
                                foregroundColor: actionForegroundColor,
                                icon: Icons.toggle_on_outlined,
                                label: AppLocalizations.of(context).activate,
                              ),
                          ],
                        ),
                        child: Builder(builder: (context) {
                          return AccessoryListItem(
                            accessory: accessory,
                            isSelected: accessory == widget.selectedAccessory,
                            distance: trailing,
                            dragHandle: ReorderableDragStartListener(
                              index: index,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.drag_handle),
                              ),
                            ),
                            herePlace: locationModel.herePlace,
                            showInactiveDivider: !accessory.isActive &&
                                accessories.indexOf(accessory) ==
                                    accessories
                                        .indexWhere((item) => !item.isActive),
                            onTap: () {
                              widget.onAccessorySelected?.call(accessory);
                              if (accessory.isActive) {
                                var lastLocation = accessory.lastLocation;
                                if (lastLocation != null) {
                                  widget.centerOnPoint?.call(lastLocation);
                                }
                              }
                            },
                            onLongPress: !accessory.isActive
                                ? null
                                : () async {
                                    await widget.loadLocationUpdates(accessory);
                                  },
                          );
                        }),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
