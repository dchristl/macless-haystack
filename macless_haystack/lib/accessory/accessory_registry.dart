import 'dart:collection';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import 'package:macless_haystack/accessory/accessory_model.dart';
import 'package:latlong2/latlong.dart';
import 'package:macless_haystack/findMy/find_my_controller.dart';
import 'package:macless_haystack/findMy/models.dart';
import 'package:macless_haystack/location/location_model.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:macless_haystack/preferences/user_preferences_model.dart';

const accessoryStorageKey = 'ACCESSORIES';
const historyStorageKey = 'HISTORY';
const _decryptionBatchSize = 8;

class AccessoryRegistry extends ChangeNotifier {
  final LocationModel locationModel;
  var _storage = const FlutterSecureStorage();
  List<Accessory> _accessories = [];
  bool loading = false;
  bool initialLoadFinished = false;
  Object? storageError;

  var logger = Logger(
    printer: PrettyPrinter(methodCount: 0),
  );

  /// Creates the accessory registry.
  ///
  /// This is used to manage the accessories of the user.
  AccessoryRegistry({required this.locationModel}) : super();

  /// A list of the user's accessories.
  UnmodifiableListView<Accessory> get accessories =>
      UnmodifiableListView(_accessories);

  /// Replaces the in-memory data for an explicitly enabled demo session.
  void setDemoAccessories(List<Accessory> demoAccessories) {
    _accessories = demoAccessories;
    for (final accessory in _accessories) {
      accessory.locationModel = locationModel;
    }
    initialLoadFinished = true;
    notifyListeners();
  }

  /// Loads the user's accessories from persistent storage.
  Future<void> loadAccessories() async {
    loading = true;
    storageError = null;
    notifyListeners();

    try {
      final serialized = await _storage.read(key: accessoryStorageKey);
      if (serialized != null) {
        final List accessoryJson = json.decode(serialized);
        final loadedAccessories = accessoryJson
            .map((val) => Accessory.fromJson(val, locationModel: locationModel))
            .toList();
        _accessories = loadedAccessories;
        await clearInvalidAccessories(_accessories);
        if (_accessories.length != loadedAccessories.length) {
          await _storeAccessories();
        }
      } else {
        _accessories = [];
      }
      await loadHistory();
    } catch (error, stackTrace) {
      storageError = error;
      logger.e(
        'Could not load accessories from secure storage',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  set setStorage(FlutterSecureStorage s) {
    _storage = s;
  }

  /// Refreshes address lookups after the geocoding preference changes.
  void refreshGeocoding() {
    for (final accessory in _accessories) {
      accessory.place = locationModel.getAddress(accessory.lastLocation);
    }
    notifyListeners();
  }

  /// Loads persisted location history and attaches matching entries to the
  /// current in-memory accessories.
  Future<void> loadHistory() async {
    String? history = await _storage.read(key: historyStorageKey);
    if (history != null) {
      Map<String, dynamic> jsonDecoded = jsonDecode(history);
      for (var item in _accessories) {
        var currElement = jsonDecoded[item.id];
        if (currElement != null) {
          item.addLocationHistory(currElement);
        }
      }
    }
  }

  /// Fetches new location reports and matches them to their accessory.
  Future<int> loadLocationReports(
      Iterable<Accessory> currentAccessories) async {
    final accessories = currentAccessories.toList(growable: false);

    // request location updates for all accessories simultaneously
    String? url = Settings.getValue<String>(endpointUrl);
    final runningLocationRequests = accessories.map((accessory) async {
      final keyPair =
          await FindMyController.getKeyPair(accessory.hashedPublicKey);
      final hashedPublicKeys = await Future.wait(
        accessory.additionalKeys.map(FindMyController.getKeyPair),
      );
      hashedPublicKeys.add(keyPair);
      return FindMyController.computeResults(hashedPublicKeys, url);
    }).toList(growable: false);

    final reportsForAccessories = await Future.wait(runningLocationRequests);
    int out = 0;
    Map<Accessory, Future<List<LocationHistoryEntry>>> historyEntries = {};
    for (var i = 0; i < accessories.length; i++) {
      var accessory = accessories[i];
      var reports = reportsForAccessories.elementAt(i);
      out += reports.length;
      logger.i(
          '${reports.length} reports fetched for ${accessory.hashedPublicKey} in total');

      if (reports.where((element) => !element.isEncrypted()).isNotEmpty) {
        var lastReport =
            reports.where((element) => !element.isEncrypted()).first;
        var reportDate =
            lastReport.timestamp ?? DateTime.fromMicrosecondsSinceEpoch(0);
        if (accessory.datePublished != null &&
            reportDate.isAfter(accessory.datePublished!)) {
          accessory.datePublished = reportDate;
          accessory.lastLocation =
              LatLng(lastReport.latitude!, lastReport.longitude!);

          // Update last battery status
          accessory.lastBatteryStatus = lastReport.batteryStatus;
          accessory.hasChangedFlag = true;
        }
      }
      historyEntries[accessory] = fillLocationHistory(reports, accessory);
    }
    // Store updated lastLocation and datePublished for accessories
    await _storeAccessories();

    await _storeHistory(historyEntries);

    initialLoadFinished = true;
    notifyListeners();
    return Future.value(out);
  }

  Future<void> _storeHistory(
      Map<Accessory, Future<List<LocationHistoryEntry>>> historyEntries) async {
    Map<String, List<LocationHistoryEntry>> historyEntriesAsJson = {};
    for (var entry in historyEntries.entries) {
      Accessory key = entry.key;
      Future<List<LocationHistoryEntry>> future = entry.value;
      List<LocationHistoryEntry> result = await future;
      var nowMinusDays = DateTime.now().subtract(const Duration(days: 7));
      var upperDayLimit =
          DateTime(nowMinusDays.year, nowMinusDays.month, nowMinusDays.day);
      var filtered = result
          .where((element) => element.end.isAfter(upperDayLimit))
          .toList();
      if (filtered.length != result.length) {
        logger.i(
            '${result.length - filtered.length} history elements have been filtered out and will be deleted due to age.');
      }
      historyEntriesAsJson[key.id] = filtered;
    }
    //find all accessories not in list (inactive or single item refresh)
    final historyEntryIds = historyEntriesAsJson.keys.toSet();
    accessories.where((a) => !historyEntryIds.contains(a.id)).forEach((a) {
      historyEntriesAsJson[a.id] = a.locationHistory;
    });

    var historyJson = jsonEncode(historyEntriesAsJson);
    await _storage.write(key: historyStorageKey, value: historyJson);
  }

  /// Stores the user's accessories in persistent storage.
  Future<void> _storeAccessories() async {
    List jsonList = _accessories.map(jsonEncode).toList();
    await _storage.write(key: accessoryStorageKey, value: jsonList.toString());
  }

  /// Adds a new accessory to this registry.
  Future<void> addAccessory(Accessory accessory) async {
    accessory.locationModel = locationModel;
    Accessory? foundOne;
    for (var acc in _accessories) {
      if (accessory.hashedPublicKey == acc.hashedPublicKey) {
        foundOne = acc;
        break; // There is already one with this id
      }
    }
    if (foundOne != null) {
      _accessories.remove(foundOne);
    }

    _accessories.add(accessory);
    await _storeAccessories();
    notifyListeners();
  }

  /// Removes [accessory] from this registry.
  Future<void> removeAccessory(Accessory accessory) async {
    _accessories.remove(accessory);
    final publicKey = await accessory.getHashedPublicKey();
    await _storage.delete(key: publicKey);

    await _storeAccessories();
    notifyListeners();
  }

  /// Decrypts and merges [reports] into [accessory] history.
  ///
  /// Already decrypted reports are skipped using their payload hashes.
  /// Coordinates outside valid latitude/longitude ranges are ignored.
  Future<List<LocationHistoryEntry>> fillLocationHistory(
      List<FindMyLocationReport> reports, Accessory accessory) async {
    final reportsToDecrypt = <FindMyLocationReport>[];
    //Decrypt only reports that are not already decrypted
    int count = 0;
    //This will be achieved by saving the hash(payload) of all already decrypted reports
    for (var i = 0; i < reports.length; i++) {
      var currHash = reports[i].hash;
      if (!accessory.containsHash(currHash)) {
        accessory.addDecryptedHash(currHash);
        logger.d('Decrypting report $i of ${reports.length} with id $currHash');
        reportsToDecrypt.add(reports[i]);
      } else {
        count++;
      }
    }
    for (var start = 0;
        start < reportsToDecrypt.length;
        start += _decryptionBatchSize) {
      final end = (start + _decryptionBatchSize < reportsToDecrypt.length)
          ? start + _decryptionBatchSize
          : reportsToDecrypt.length;
      await Future.wait(
        reportsToDecrypt.sublist(start, end).map((report) => report.decrypt()),
      );
    }
    final decryptedReports = reportsToDecrypt;
    logger.d(
        '${reports.length - count} reports decrypted. Decryption of $count reports skipped, because they are already fetched and decrypted.');
    //All hashes, that are not in the reports anymore can be deleted, because they are out of time
    accessory.removeOldHashes();
    //Sort by date
    decryptedReports.sort((a, b) {
      var aDate = a.timestamp ?? DateTime(1970);
      var bDate = b.timestamp ?? DateTime(1970);
      return aDate.compareTo(bDate);
    });

    //Update the latest timestamp
    if (decryptedReports.isNotEmpty) {
      var lastReport = decryptedReports[decryptedReports.length - 1];
      var oldTs = accessory.datePublished;
      var latestReportTS = lastReport.timestamp ?? DateTime(1971);

      if (oldTs == null || oldTs.isBefore(latestReportTS)) {
        //only an actualization if oldTS is not set or is older than the latest of the new ones
        accessory.lastLocation =
            LatLng(lastReport.latitude!, lastReport.longitude!);
        accessory.datePublished = latestReportTS;

        //Update alway battery status
        accessory.lastBatteryStatus = lastReport.batteryStatus;

        accessory.hasChangedFlag = true;

        notifyListeners(); //redraw the UI, if the timestamp has changed
      }
    }

//add to history in correct order
    for (var i = 0; i < decryptedReports.length; i++) {
      FindMyLocationReport report = decryptedReports[i];
      if (report.longitude!.abs() <= 180 && report.latitude!.abs() <= 90) {
        accessory.addLocationHistoryEntry(report);
      } else {
        logger.d(
            'Report skipped, because of anomaly data (lat: ${report.latitude}, lon: ${report.longitude}, acc: ${report.accuracy})');
      }
    }
    await _storeAccessories();
    return accessory.locationHistory;
  }

  /// Updates [oldAccessory] with the values from [newAccessory].
  Future<void> editAccessory(
      Accessory oldAccessory, Accessory newAccessory) async {
    oldAccessory.update(newAccessory);
    await _storeAccessories();
    notifyListeners();
  }

  /// Removes loaded accessories whose private key is no longer in secure storage.
  Future<void> clearInvalidAccessories(
      List<Accessory> loadedAccessories) async {
    List<int> indicesToRemove = [];
    for (int i = 0; i < accessories.length; i++) {
      bool containsKey =
          await _storage.containsKey(key: accessories[i].hashedPublicKey);
      if (!containsKey) {
        // Invalid Element should be removed
        indicesToRemove.add(i);
      }
    }
    for (int index in indicesToRemove.reversed) {
      loadedAccessories.removeAt(index);
    }
  }

  /// Clears report-derived state and persisted history for [accessory].
  Future<void> deleteData(Accessory accessory) async {
    accessory.lastBatteryStatus = null;
    accessory.lastLocation = null;
    accessory.hashesWithTS.clear();
    accessory.datePublished = DateTime(1970);
    accessory.place = Future.value(null);
    accessory.locationHistory.clear();
    await _removeHistoryEntry(accessory);
    await _storeAccessories();
    notifyListeners();
  }

  Future<void> _removeHistoryEntry(Accessory accessoryToRemove) async {
    String? history = await _storage.read(key: historyStorageKey);
    if (history == null || history.isEmpty) {
      return;
    }
    Map<String, dynamic> historyMap = jsonDecode(history);

    historyMap.remove(accessoryToRemove.id);

    await _storage.write(key: historyStorageKey, value: jsonEncode(historyMap));
  }

  /// Persists a reordered [newOrder] without changing accessory data.
  Future<void> saveOrderUpdates(List<Accessory> newOrder) async {
    final Map<Accessory, int> positionMap = {
      for (int i = 0; i < newOrder.length; i++) newOrder[i]: i,
    };
    _accessories.sort((a, b) => positionMap[a]!.compareTo(positionMap[b]!));
    await _storeAccessories();
  }
}
