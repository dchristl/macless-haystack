import 'package:universal_io/io.dart';

import 'package:material_ui/material_ui.dart';
import 'package:geocoding/geocoding.dart';
import 'package:macless_haystack/accessory/accessory_icon.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';
import 'package:macless_haystack/location/location_model.dart';
import 'package:intl/intl.dart';

import 'accessory_battery.dart';

class AccessoryListItem extends StatefulWidget {
  final Accessory accessory;
  final Widget? distance;
  final Widget? dragHandle;
  final Placemark? herePlace;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool showInactiveDivider;
  final bool isSelected;

  const AccessoryListItem({
    super.key,
    required this.accessory,
    required this.onTap,
    this.onLongPress,
    this.distance,
    this.dragHandle,
    this.herePlace,
    this.showInactiveDivider = false,
    this.isSelected = false,
  });

  @override
  AccessoryListItemState createState() => AccessoryListItemState();
}

class AccessoryListItemState extends State<AccessoryListItem> {
  Color _tileColor = Colors.transparent;

  @override
  Widget build(BuildContext context) {
    var hasChanged = widget.accessory.hasChangedFlag;
    if (hasChanged) {
      _tileColor = widget.accessory.color.withAlpha(50);
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          widget.accessory.hasChangedFlag = false;
          setState(() {
            _tileColor = Colors.transparent;
          });
        }
      });
    }
    return FutureBuilder<Placemark?>(
      future: widget.accessory.place,
      builder: (BuildContext context, AsyncSnapshot<Placemark?> snapshot) {
        final l10n = AppLocalizations.of(context);
        final coordinates = widget.accessory.lastLocation != null
            ? '${widget.accessory.lastLocation!.latitude.toStringAsFixed(4)}, ${widget.accessory.lastLocation!.longitude.toStringAsFixed(4)}'
            : l10n.locationUnavailable;
        String locationString = coordinates;

        if (snapshot.hasData && snapshot.data != null) {
          locationString = _formatPlacemark(snapshot.data!, l10n);
        } else if (snapshot.hasError &&
            snapshot.error is GeocodingRateLimitException) {
          locationString = '$coordinates\n${l10n.geocodingRateLimitExceeded}';
        } else if (widget.accessory.locationModel != null &&
            !widget.accessory.locationModel!.geocodingEnabled &&
            widget.accessory.lastLocation != null) {
          locationString = '$coordinates\n${l10n.geocodingEnableHint}';
        }
        final dateString =
            _formatLocationAge(widget.accessory.datePublished, l10n);
        final item = AnimatedContainer(
            duration: const Duration(milliseconds: 300), // Sanfter Übergang
            color: widget.isSelected
                ? Theme.of(context).colorScheme.primaryContainer
                : _tileColor,
            child: ListTile(
              onTap: widget.onTap,
              title: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.accessory.name +
                        (widget.accessory.isActive
                            ? ''
                            : ' (${l10n.inactiveAccessories.toLowerCase()})'),
                    style: TextStyle(
                      color: widget.accessory.isActive
                          ? Theme.of(context).colorScheme.onSurface
                          : Theme.of(context).disabledColor,
                    ),
                  ),
                  const SizedBox(width: 5),
                  _buildIcon(),
                ],
              ),
              subtitle: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Text(locationString + dateString),
              ),
              trailing: widget.distance == null && widget.dragHandle == null
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.distance != null) widget.distance!,
                        if (widget.distance != null &&
                            widget.dragHandle != null)
                          const SizedBox(width: 16),
                        if (widget.dragHandle != null) widget.dragHandle!,
                      ],
                    ),
              dense: true,
              leading: GestureDetector(
                onLongPress: widget.onLongPress,
                child: AccessoryIcon(
                  icon: widget.accessory.icon,
                  color: widget.accessory.color,
                ),
              ),
            ));

        if (!widget.showInactiveDivider) {
          return item;
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1),
            ListTile(
              dense: true,
              title: Text(
                l10n.inactiveAccessories,
                style: TextStyle(
                  color: Theme.of(context).disabledColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            item,
          ],
        );
      },
    );
  }

  String _formatPlacemark(Placemark place, AppLocalizations l10n) {
    final street = [
      place.street,
      place.subThoroughfare,
    ].where(_hasText).join(' ');
    final parts = <String>[
      if (_hasText(place.name) && place.name != place.street) place.name!,
      if (street.isNotEmpty) street,
      if (_hasText(place.subLocality)) place.subLocality!,
      if (_hasText(place.locality)) place.locality!,
      if (_hasText(place.postalCode)) place.postalCode!,
      if (_hasText(place.subAdministrativeArea)) place.subAdministrativeArea!,
      if (_hasText(place.administrativeArea)) place.administrativeArea!,
      if (_hasText(place.country)) place.country!,
    ];
    return parts.isEmpty ? l10n.locationUnavailable : parts.join(', ');
  }

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

  String _formatLocationAge(DateTime? date, AppLocalizations l10n) {
    if (date == null || date == DateTime(1970)) {
      return '';
    }

    final age = DateTime.now().difference(date);
    if (age.isNegative || age.inMinutes < 1) {
      return l10n.justNow;
    }
    if (age.inMinutes < 60) {
      return l10n.minutesAgo(age.inMinutes);
    }
    if (age.inHours < 24) {
      return l10n.hoursAgo(age.inHours);
    }
    if (age.inDays < 7) {
      return l10n.daysAgo(age.inDays);
    }

    return ' · ${DateFormat.yMMMd(Platform.localeName).format(date)}';
  }

  Widget _buildIcon() {
    switch (widget.accessory.lastBatteryStatus) {
      case AccessoryBatteryStatus.ok:
        return const Icon(Icons.battery_full, color: Colors.green, size: 15);
      case AccessoryBatteryStatus.medium:
        return const Icon(Icons.battery_3_bar, color: Colors.orange, size: 15);
      case AccessoryBatteryStatus.low:
        return const Icon(Icons.battery_1_bar, color: Colors.red, size: 15);
      case AccessoryBatteryStatus.criticalLow:
        return const Icon(Icons.battery_alert, color: Colors.red, size: 15);
      default:
        return const SizedBox(width: 15);
    }
  }
}
