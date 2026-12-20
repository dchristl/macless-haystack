import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:logger/logger.dart';
import 'package:pointycastle/ecc/api.dart';

// ignore: implementation_imports
import 'package:pointycastle/src/utils.dart' as pc_utils;
import 'package:macless_haystack/findMy/find_my_controller.dart';
import 'package:macless_haystack/findMy/decrypt_reports.dart';
import 'package:macless_haystack/accessory/accessory_battery.dart';

/// Represents a decrypted FindMyReport.
class FindMyLocationReport {
  static final logger = Logger(
    printer: PrettyPrinter(methodCount: 0),
  );
  static const pointCorrection = 0xFFFFFFFF / 10000000;
  double? latitude;
  double? longitude;
  int? accuracy;
  DateTime? timestamp;
  int? confidence;
  AccessoryBatteryStatus? batteryStatus;
  Map<String, dynamic>? result;

  String? base64privateKey;
  final DecryptReportsContext? decryptContext;

  String? id;
  String? hash;

  FindMyLocationReport(this.latitude, this.longitude, this.accuracy,
      this.timestamp, this.confidence, this.batteryStatus,
      {this.decryptContext});

  FindMyLocationReport.withHash(
      this.latitude, this.longitude, this.timestamp, this.hash,
      {this.decryptContext}) {
    accuracy = 50;
  }

  FindMyLocationReport.decrypted(
      Map<String, dynamic> result, this.base64privateKey, this.id,
      {this.decryptContext})
      : result = result {
    hash = result['payload'] as String?;
  }

  /// Returns the report coordinates as a simple [Location] value.
  Location get location => Location(latitude!, longitude!);

  /// Whether this report still contains encrypted data.
  bool isEncrypted() {
    return latitude == null;
  }

  /// Returns the hashed advertisement key associated with this report.
  String? getId() {
    return id;
  }

  /// Decrypts this report and replaces its transient payload with coordinates,
  /// timestamp, accuracy, confidence, and battery status.
  ///
  /// The private key and encrypted result are removed after a successful
  /// decryption because they are no longer needed.
  Future<void> decrypt() async {
    {
      await Future.delayed(const Duration(
          milliseconds: 1)); //Is needed otherwise is executed synchron
      final encryptedResult = result;
      if (isEncrypted() && encryptedResult != null) {
        FindMyReport report = FindMyReport(
            base64Decode(encryptedResult['payload'] as String),
            id!,
            encryptedResult['statusCode'] as int);

        final context = decryptContext ??
            DecryptReports.createContext(base64Decode(base64privateKey!));
        FindMyLocationReport decryptedReport =
            await DecryptReports.decryptReport(report, context: context);
        latitude = correctCoordinate(decryptedReport.latitude!, 90);
        longitude = correctCoordinate(decryptedReport.longitude!, 180);
        accuracy = decryptedReport.accuracy;
        timestamp = decryptedReport.timestamp;
        confidence = decryptedReport.confidence;
        result = null;
        base64privateKey = null;
        batteryStatus = decryptedReport.batteryStatus;
      }
    }
  }

  /// Correction caused by overflow, when point is outside range
  double correctCoordinate(double coordinate, int threshold) {
    if (coordinate > threshold) {
      coordinate = coordinate - pointCorrection;
    }
    if (coordinate < -threshold) {
      coordinate = coordinate + pointCorrection;
    }
    return coordinate;
  }
}

/// A latitude/longitude pair returned by a report.
class Location {
  double latitude;
  double longitude;

  Location(this.latitude, this.longitude);
}

/// FindMy report returned by the FindMy Network
class FindMyReport {
  Uint8List payload;
  String id;
  int statusCode;

  int? confidence;
  DateTime? timestamp;

  FindMyReport(this.payload, this.id, this.statusCode);

  FindMyReport.completeInit(
      this.payload, this.id, this.statusCode, this.confidence, this.timestamp);
}

/// An EC key pair used to derive and resolve Find My advertisement keys.
class FindMyKeyPair {
  final ECPublicKey _publicKey;
  final ECPrivateKey _privateKey;
  final String hashedPublicKey;
  String? privateKeyBase64;

  /// Time when this key was used to send BLE advertisements
  DateTime startTime;

  /// Duration from start time how long the key was used to send BLE advertisements
  double duration;

  FindMyKeyPair(this._publicKey, this.hashedPublicKey, this._privateKey,
      this.startTime, this.duration);

  String getBase64PublicKey() {
    return base64Encode(_publicKey.Q!.getEncoded(false));
  }

  String getBase64PrivateKey() {
    return base64Encode(pc_utils.encodeBigIntAsUnsigned(_privateKey.d!));
  }

  String getBase64AdvertisementKey() {
    return base64Encode(_getAdvertisementKey());
  }

  Uint8List _getAdvertisementKey() {
    var pkBytes = _publicKey.Q!.getEncoded(true);
    //Drop first byte to get the 28byte version
    var key = pkBytes.sublist(1, pkBytes.length);
    return key;
  }

  String getHashedAdvertisementKey() {
    var key = _getAdvertisementKey();
    return FindMyController.getHashedPublicKey(publicKeyBytes: key);
  }
}
