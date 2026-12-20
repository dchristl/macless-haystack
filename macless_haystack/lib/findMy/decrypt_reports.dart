import 'dart:typed_data';

import 'package:pointycastle/export.dart';

// ignore: implementation_imports
import 'package:pointycastle/src/utils.dart' as pc_utils;
import 'package:macless_haystack/findMy/wasm_decryptor_stub.dart'
    if (dart.library.js_interop) 'package:macless_haystack/findMy/wasm_decryptor_web.dart'
    as wasm_decryptor;
import 'package:macless_haystack/findMy/models.dart';
import 'package:macless_haystack/accessory/accessory_battery.dart';

/// AES-GCM and secp224r1 helpers for decrypting Find My reports.
///
/// The implementation follows the report payload layout: timestamp and
/// confidence, ephemeral public key, encrypted coordinates/status, and
/// authentication tag.
class DecryptReportsContext {
  final ECCurve_secp224r1 curve;
  final Uint8List privateKeyBytes;

  late final ECPrivateKey privateKey = ECPrivateKey(
    pc_utils.decodeBigIntWithSign(1, privateKeyBytes),
    curve,
  );

  DecryptReportsContext._(this.curve, this.privateKeyBytes);
}

class DecryptReports {
  static final _curveDomainParam = ECCurve_secp224r1();
  static const _useRustWasmDecryptor =
      bool.fromEnvironment('dart.tool.dart2wasm') &&
          bool.fromEnvironment('USE_RUST_DECRYPTOR', defaultValue: true);

  /// Creates reusable decryption state for reports sharing a private key.
  static DecryptReportsContext createContext(Uint8List key) {
    return DecryptReportsContext._(_curveDomainParam, Uint8List.fromList(key));
  }

  /// Decrypts a given [FindMyReport] with a private key or reusable context.
  static Future<FindMyLocationReport> decryptReport(FindMyReport report,
      {Uint8List? key, DecryptReportsContext? context}) async {
    if (context == null && key == null) {
      throw ArgumentError('Either key or context must be provided');
    }
    final decryptionContext = context ?? createContext(key!);
    var payloadData = report.payload;
    if (payloadData.length > 88) {
      final modifiedData = Uint8List(payloadData.length - 1);
      modifiedData.setRange(0, 4, payloadData);
      modifiedData.setRange(4, modifiedData.length, payloadData, 5);
      payloadData = modifiedData;
    }

    final ephemeralKeyBytes = payloadData.sublist(5, 62);
    final encData = payloadData.sublist(62, 72);
    final tag = payloadData.sublist(72, payloadData.length);

    _decodeTimeAndConfidence(payloadData, report);

    final Uint8List decryptedPayload;
    if (_useRustWasmDecryptor) {
      decryptedPayload = await wasm_decryptor.decryptReport(
        decryptionContext.privateKeyBytes,
        payloadData,
      );
    } else {
      final decodePoint =
          decryptionContext.curve.curve.decodePoint(ephemeralKeyBytes);
      final ephemeralPublicKey =
          ECPublicKey(decodePoint, decryptionContext.curve);
      final Uint8List sharedKeyBytes =
          _ecdh(ephemeralPublicKey, decryptionContext.privateKey);
      final Uint8List derivedKey = _kdf(sharedKeyBytes, ephemeralKeyBytes);
      decryptedPayload = _decryptPayload(encData, derivedKey, tag);
    }
    final locationReport = _decodePayload(decryptedPayload, report);

    return locationReport;
  }

  /// Decodes the unencrypted timestamp and confidence
  static void _decodeTimeAndConfidence(
      Uint8List payloadData, FindMyReport report) {
    final seenTimeStamp =
        payloadData.sublist(0, 4).buffer.asByteData().getInt32(0, Endian.big);
    final timestamp =
        DateTime.utc(2001).add(Duration(seconds: seenTimeStamp)).toLocal();
    final confidence = payloadData.elementAt(4);
    report.timestamp = timestamp;
    report.confidence = confidence;
  }

  /// Performs an Elliptic Curve Diffie-Hellman with the given keys.
  /// Returns the derived raw key data.
  static Uint8List _ecdh(
      ECPublicKey ephemeralPublicKey, ECPrivateKey privateKey) {
    final sharedKey = ephemeralPublicKey.Q! * privateKey.d;

    final bytes = sharedKey!.x!
        .toBigInteger()!
        .toUnsigned(28 * 8)
        .toRadixString(16)
        .padLeft(28 * 2, '0');
    return Uint8List.fromList(List.generate(
        28, (i) => int.parse(bytes.substring(i * 2, i * 2 + 2), radix: 16)));
  }

  /// Decodes the raw decrypted payload and constructs and returns
  /// the resulting [FindMyLocationReport].
  static FindMyLocationReport _decodePayload(
      Uint8List payload, FindMyReport report) {
    final latitude = payload.buffer.asByteData(0, 4).getInt32(0, Endian.big);
    final longitude = payload.buffer.asByteData(4, 4).getInt32(0, Endian.big);
    final accuracy = payload.buffer.asByteData(8, 1).getUint8(0);
    final status = payload.buffer.asByteData(9, 1).getUint8(0);

    AccessoryBatteryStatus? batteryStatus;
    //STATUS_FLAG_BATTERY_UPDATES_SUPPORT is set (macless firmware) or status is not zero (pix firmware)
    if (status & 00100000 != 0 || status > 0) {
      switch (status >> 6) {
        // get highest 2 bits
        case 0:
          batteryStatus = AccessoryBatteryStatus.ok;
          break;
        case 1:
          batteryStatus = AccessoryBatteryStatus.medium;
          break;
        case 2:
          batteryStatus = AccessoryBatteryStatus.low;
          break;
        case 3:
          batteryStatus = AccessoryBatteryStatus.criticalLow;
          break;
        default:
          batteryStatus = null;
      }
    }
    final latitudeDec = latitude / 10000000.0;
    final longitudeDec = longitude / 10000000.0;

    return FindMyLocationReport(latitudeDec, longitudeDec, accuracy,
        report.timestamp, report.confidence, batteryStatus);
  }

  /// Decrypts the given cipher text with the key data using an AES-GCM block cipher.
  /// Returns the decrypted raw data.
  static Uint8List _decryptPayload(
      Uint8List cipherText, Uint8List symmetricKey, Uint8List tag) {
    final decryptionKey = symmetricKey.sublist(0, 16);
    final iv = symmetricKey.sublist(16, symmetricKey.length);

    final aesGcm = GCMBlockCipher(AESEngine())
      ..init(
          false,
          AEADParameters(KeyParameter(decryptionKey), tag.lengthInBytes * 8, iv,
              Uint8List(0)));

    final ciphertextAndTag = Uint8List(cipherText.length + tag.length)
      ..setRange(0, cipherText.length, cipherText)
      ..setRange(cipherText.length, cipherText.length + tag.length, tag);
    final plainText = Uint8List(cipherText.length);
    var offset = aesGcm.processBytes(
      ciphertextAndTag,
      0,
      ciphertextAndTag.length,
      plainText,
      0,
    );
    offset += aesGcm.doFinal(plainText, offset);
    return Uint8List.sublistView(plainText, 0, offset);
  }

  /// ANSI X.963 key derivation to calculate the actual (symmetric) advertisement
  /// key and returns the raw key data.
  static Uint8List _kdf(Uint8List secret, Uint8List ephemeralKey) {
    var shaDigest = SHA256Digest();
    shaDigest.update(secret, 0, secret.length);

    var counter = 1;
    var counterData = ByteData(4)..setUint32(0, counter);
    var counterDataBytes = counterData.buffer.asUint8List();
    shaDigest.update(counterDataBytes, 0, counterDataBytes.lengthInBytes);

    shaDigest.update(ephemeralKey, 0, ephemeralKey.lengthInBytes);

    Uint8List out = Uint8List(shaDigest.digestSize);
    shaDigest.doFinal(out, 0);

    return out;
  }
}
