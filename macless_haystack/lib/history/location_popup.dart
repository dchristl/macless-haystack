import 'package:universal_io/io.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:macless_haystack/l10n/app_localizations.dart';

class LocationPopup extends Marker {
  final LatLng location;
  final DateTime time;
  final DateTime end;
  final BuildContext ctx;
  final Future<Placemark?> address;
  final bool geocodingEnabled;

  LocationPopup({
    super.key,
    required this.location,
    required this.time,
    required this.end,
    required this.ctx,
    required this.address,
    required this.geocodingEnabled,
  }) : super(
          width: 300,
          height: 1,
          point: location,
          alignment: Alignment.topCenter,
          child: OverflowBox(
            minWidth: 300,
            maxWidth: 300,
            minHeight: 0,
            maxHeight: double.infinity,
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 70),
              child: Card(
                margin: EdgeInsets.zero,
                elevation: 5,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Builder(builder: (context) {
                    final theme = Theme.of(context);
                    final locale = Platform.localeName;
                    final duration = end.difference(time);
                    final hours = duration.inHours;
                    final minutes = duration.inMinutes.remainder(60);
                    final durationText = hours > 0
                        ? '$hours h ${minutes.toString().padLeft(2, '0')} min'
                        : '${duration.inMinutes} min';
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.schedule,
                              size: 18, color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${DateFormat.MMMd(locale).format(time)} · ${DateFormat.jm(locale).format(time)}–${DateFormat.jm(locale).format(end)}',
                              style: theme.textTheme.titleSmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ]),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            durationText,
                            style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.onSecondaryContainer),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Divider(height: 12, color: theme.dividerColor),
                        Row(children: [
                          Icon(Icons.place_outlined,
                              size: 18, color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(ctx).latitudeLongitude(
                                location.latitude.toStringAsFixed(5),
                                location.longitude.toStringAsFixed(5),
                              ),
                              style: theme.textTheme.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ]),
                        FutureBuilder<Placemark?>(
                          future: address,
                          builder: (context, snapshot) {
                            final place = snapshot.data;
                            final addressParts = <String>[];
                            void addPart(String? value) {
                              final part = value?.trim();
                              if (part != null &&
                                  part.isNotEmpty &&
                                  !addressParts.any((existing) =>
                                      existing.toLowerCase() ==
                                      part.toLowerCase())) {
                                addressParts.add(part);
                              }
                            }

                            if (place != null) {
                              addPart(place.name);
                              final street = [
                                place.subThoroughfare,
                                place.thoroughfare,
                              ]
                                  .where((part) =>
                                      part != null && part.trim().isNotEmpty)
                                  .join(' ');
                              addPart(street);
                              addPart(place.subLocality);
                              addPart(place.postalCode);
                              addPart(place.locality);
                              addPart(place.subAdministrativeArea);
                              addPart(place.administrativeArea);
                              addPart(place.country);
                            }
                            final l10n = AppLocalizations.of(ctx);
                            final addressText = addressParts.isNotEmpty
                                ? addressParts.join(', ')
                                : (geocodingEnabled
                                    ? ''
                                    : l10n.geocodingEnableHint);
                            if (addressText.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 5, left: 26),
                              child: Text(
                                addressText,
                                style: theme.textTheme.bodyMedium,
                                maxLines: 4,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
          rotate: true,
        );
}
