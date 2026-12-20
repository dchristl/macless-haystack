import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart' as geocode;
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GeocodingRateLimitException implements Exception {}

class LocationModel extends ChangeNotifier {
  static const _photonCachePrefix = 'photon_geocode_';
  static const _photonCacheLifetime = Duration(days: 30);
  static final Map<String, Future<geocode.Placemark?>> _pendingPhotonRequests =
      {};
  static Future<SharedPreferences>? _preferences;

  bool _geocodingEnabled;

  LatLng? here;
  geocode.Placemark? herePlace;
  StreamSubscription<LocationData>? locationStream;
  bool initialLocationSet = false;
  Location location = Location();

  var logger = Logger(
    printer: PrettyPrinter(methodCount: 0),
  );

  LocationModel({bool geocodingEnabled = false})
      : _geocodingEnabled = geocodingEnabled;

  bool get geocodingEnabled => _geocodingEnabled;

  void setGeocodingEnabled(bool enabled) {
    if (_geocodingEnabled == enabled) {
      return;
    }
    _geocodingEnabled = enabled;
    if (!enabled) {
      herePlace = null;
      notifyListeners();
      return;
    }
    _refreshCurrentAddress();
  }

  /// Requests access to the device location from the user.
  ///
  /// Initializes the location services and requests location
  /// access from the user if it is not already granted.
  /// Returns if location access was granted.
  Future<bool> requestLocationAccess() async {
    bool serviceEnabled;
    PermissionStatus permissionGranted;

    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return false;
      }
    }

    permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied ||
        permissionGranted == PermissionStatus.deniedForever) {
      permissionGranted = await location.requestPermission();
    }
    if (permissionGranted != PermissionStatus.granted) {
      return false;
    }
    return true;
  }

  /// Requests location updates from the platform.
  ///
  /// Listeners will be notified about location changes.
  Future<void> requestLocationUpdates() async {
    var permissionGranted = await requestLocationAccess();
    if (permissionGranted) {
      // Handle future location updates
      locationStream ??= location.onLocationChanged.listen(_updateLocation);

      var locationData = await location.getLocation();
      // Fetch the current location
      _updateLocation(locationData);
    } else {
      initialLocationSet = true;
      if (locationStream != null) {
        locationStream?.cancel();
        locationStream = null;
      }
      _removeCurrentLocation();
      notifyListeners();
    }
  }

  /// Updates the current location if new location data is available.
  ///
  /// Additionally updates the current address information to match
  /// the new location.
  void _updateLocation(LocationData locationData) {
    logger.d(
        'Location here: ${locationData.latitude}, ${locationData.longitude}');
    here = LatLng(locationData.latitude, locationData.longitude);
    initialLocationSet = true;
    getAddress(here).then((value) {
      if (_geocodingEnabled) {
        herePlace = value;
        notifyListeners();
      }
    }, onError: (Object error, StackTrace stackTrace) {
      logger.w('Unable to geocode current location',
          error: error, stackTrace: stackTrace);
    });
    notifyListeners();
  }

  void _refreshCurrentAddress() {
    getAddress(here).then((value) {
      if (_geocodingEnabled) {
        herePlace = value;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  /// Cancels the listening for location updates.
  void cancelLocationUpdates() {
    if (locationStream != null) {
      locationStream?.cancel();
      locationStream = null;
    }
    _removeCurrentLocation();
    notifyListeners();
  }

  /// Resets the currently stored location and address information
  void _removeCurrentLocation() {
    here = null;
    herePlace = null;
  }

  /// Returns the address for a given geolocation (latitude & longitude).
  ///
  /// Uses Photon on platforms without a native geocoder.
  Future<geocode.Placemark?> getAddress(LatLng? location) async {
    if (location == null || !_geocodingEnabled) {
      return null;
    }
    double lat = location.latitude;
    double lng = location.longitude;

    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return _getPhotonAddress(lat, lng);
    }

    try {
      final geocoding = geocode.Geocoding();
      if (!await geocoding.isPresent()) {
        return await _getPhotonAddress(lat, lng);
      }
      final placemarks = await geocoding.placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) {
        return await _getPhotonAddress(lat, lng);
      }
      return placemarks.first;
    } on MissingPluginException {
      return await _getPhotonAddress(lat, lng);
    } on PlatformException {
      return await _getPhotonAddress(lat, lng);
    }
  }

  Future<geocode.Placemark?> _getPhotonAddress(
      double latitude, double longitude) {
    final key = _photonCacheKey(latitude, longitude);
    final pending = _pendingPhotonRequests[key];
    if (pending != null) {
      return pending;
    }
    final request = _loadPhotonAddress(key);
    _pendingPhotonRequests[key] = request;
    request.then<void>(
      (_) => _pendingPhotonRequests.remove(key),
      onError: (Object error, StackTrace stackTrace) {
        _pendingPhotonRequests.remove(key);
      },
    );
    return request;
  }

  Future<geocode.Placemark?> _loadPhotonAddress(String key) async {
    final cached = await _readPhotonCache(key);
    if (cached != null) {
      return cached;
    }

    final coordinates = key.substring(_photonCachePrefix.length).split('_');
    final uri = Uri.https('photon.komoot.io', '/reverse', {
      'lat': coordinates[0],
      'lon': coordinates[1],
    });

    try {
      final response = await http.get(uri, headers: const {
        'Accept': 'application/json',
      });
      if (response.statusCode == 429) {
        throw GeocodingRateLimitException();
      }
      if (response.statusCode != 200) {
        logger.w('Photon geocoding returned HTTP ${response.statusCode}');
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        logger.w('Photon geocoding returned an invalid response');
        return null;
      }
      final features = decoded['features'];
      if (features is! List || features.isEmpty) {
        return null;
      }
      final firstFeature = features.first;
      if (firstFeature is! Map<String, dynamic>) {
        return null;
      }
      final properties = firstFeature['properties'];
      if (properties is! Map<String, dynamic>) {
        return null;
      }

      final placemark = _placemarkFromPhoton(properties);
      if (placemark == null) {
        return null;
      }
      await _writePhotonCache(key, placemark);
      return placemark;
    } on FormatException catch (error, stackTrace) {
      logger.w('Unable to parse Photon response',
          error: error, stackTrace: stackTrace);
      return null;
    } on http.ClientException catch (error, stackTrace) {
      logger.w('Photon geocoding request failed',
          error: error, stackTrace: stackTrace);
      return null;
    }
  }

  String _photonCacheKey(double latitude, double longitude) {
    return '$_photonCachePrefix'
        '${latitude.toStringAsFixed(3)}_${longitude.toStringAsFixed(3)}';
  }

  Future<geocode.Placemark?> _readPhotonCache(String key) async {
    final preferences = await _getPreferences();
    final encoded = preferences.getString(key);
    if (encoded == null) {
      return null;
    }
    try {
      final cached = jsonDecode(encoded);
      if (cached is! Map<String, dynamic>) {
        return null;
      }
      final expiresAt = DateTime.tryParse(cached['expiresAt'] as String? ?? '');
      if (expiresAt == null || expiresAt.isBefore(DateTime.now())) {
        await preferences.remove(key);
        return null;
      }
      return _placemarkFromCache(cached);
    } on FormatException {
      await preferences.remove(key);
      return null;
    }
  }

  Future<void> _writePhotonCache(
      String key, geocode.Placemark placemark) async {
    final preferences = await _getPreferences();
    final values = <String, String?>{
      'name': placemark.name,
      'street': placemark.street,
      'postalCode': placemark.postalCode,
      'administrativeArea': placemark.administrativeArea,
      'subAdministrativeArea': placemark.subAdministrativeArea,
      'locality': placemark.locality,
      'subLocality': placemark.subLocality,
      'thoroughfare': placemark.thoroughfare,
      'subThoroughfare': placemark.subThoroughfare,
      'expiresAt': DateTime.now().add(_photonCacheLifetime).toIso8601String(),
    };
    values.removeWhere((key, value) => value == null);
    await preferences.setString(key, jsonEncode(values));
  }

  Future<SharedPreferences> _getPreferences() {
    return _preferences ??= SharedPreferences.getInstance();
  }

  geocode.Placemark? _placemarkFromPhoton(Map<String, dynamic> properties) {
    String? value(String key) => properties[key] as String?;
    final name = value('name');
    final street = value('street') ?? (value('type') == 'street' ? name : null);
    final locality =
        value('city') ?? value('town') ?? value('village') ?? value('locality');
    final subLocality = value('locality') ?? value('suburb');
    if (name == null && street == null && locality == null) {
      return null;
    }
    return geocode.Placemark(
      name: name == street ? null : name,
      street: street,
      postalCode: value('postcode'),
      administrativeArea: value('state'),
      subAdministrativeArea:
          value('district') ?? value('county') ?? value('municipality'),
      locality: locality,
      subLocality: subLocality,
      thoroughfare: street,
      subThoroughfare: value('housenumber'),
    );
  }

  geocode.Placemark _placemarkFromCache(Map<String, dynamic> cached) {
    String? value(String key) => cached[key] as String?;
    return geocode.Placemark(
      name: value('name'),
      street: value('street'),
      postalCode: value('postalCode'),
      administrativeArea: value('administrativeArea'),
      subAdministrativeArea: value('subAdministrativeArea'),
      locality: value('locality'),
      subLocality: value('subLocality'),
      thoroughfare: value('thoroughfare'),
      subThoroughfare: value('subThoroughfare'),
    );
  }
}
