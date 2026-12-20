import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:macless_haystack/findMy/decrypt_reports.dart';
import 'package:macless_haystack/findMy/models.dart';
import 'package:pointycastle/export.dart';

void main() {
  test('decrypts authenticated reports and rejects an invalid tag', () async {
    final key = Uint8List(28)..[27] = 1;
    final payload = _createEncryptedPayload();
    final context = DecryptReports.createContext(key);

    final location = await DecryptReports.decryptReport(
      FindMyReport(Uint8List.fromList(payload), 'valid-report', 200),
      context: context,
    );
    expect(location.latitude, closeTo(37.7749, 0.0000001));
    expect(location.longitude, closeTo(-122.4194, 0.0000001));

    payload[87] ^= 1;
    await expectLater(
      DecryptReports.decryptReport(
        FindMyReport(payload, 'tampered-report', 200),
        context: context,
      ),
      throwsA(isA<InvalidCipherTextException>()),
    );
  });
}

Uint8List _createEncryptedPayload() {
  final curve = ECCurve_secp224r1();
  final privateKey = ECPrivateKey(BigInt.one, curve);
  final ephemeralPublicKey = curve.G * BigInt.from(2);
  final ephemeralKey = ephemeralPublicKey!.getEncoded(false);
  final sharedPoint = curve.curve.decodePoint(ephemeralKey)! * privateKey.d;
  final sharedKeyHex = sharedPoint!.x!
      .toBigInteger()!
      .toUnsigned(224)
      .toRadixString(16)
      .padLeft(56, '0');
  final sharedKey = Uint8List.fromList(List.generate(
    28,
    (index) =>
        int.parse(sharedKeyHex.substring(index * 2, index * 2 + 2), radix: 16),
  ));
  final digest = SHA256Digest()
    ..update(sharedKey, 0, sharedKey.length)
    ..update(Uint8List.fromList([0, 0, 0, 1]), 0, 4)
    ..update(ephemeralKey, 0, ephemeralKey.length);
  final derivedKey = Uint8List(digest.digestSize);
  digest.doFinal(derivedKey, 0);

  final plaintext = Uint8List(10);
  ByteData.sublistView(plaintext)
    ..setInt32(0, 377749000, Endian.big)
    ..setInt32(4, -1224194000, Endian.big)
    ..setUint8(8, 50)
    ..setUint8(9, 1);
  final encryptedPayload = GCMBlockCipher(AESEngine())
    ..init(
      true,
      AEADParameters(
        KeyParameter(derivedKey.sublist(0, 16)),
        128,
        derivedKey.sublist(16),
        Uint8List(0),
      ),
    );
  final ciphertextAndTag = encryptedPayload.process(plaintext);
  final payload = Uint8List(88)
    ..[3] = 1
    ..[4] = 1
    ..setRange(5, 62, ephemeralKey)
    ..setRange(62, 88, ciphertextAndTag);
  return payload;
}
