import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:macless_haystack/findMy/decrypt_reports.dart';
import 'package:macless_haystack/findMy/models.dart';
import 'package:pointycastle/export.dart';
import 'package:web/web.dart' as web;

const _reportCount = 20;
const _repetitions = 7;
const _usingRustWasm = bool.fromEnvironment('dart.tool.dart2wasm') &&
    bool.fromEnvironment('USE_RUST_DECRYPTOR', defaultValue: true);

Future<void> main() async {
  final key = Uint8List.fromList(
    List<int>.generate(28, (index) => index + 1),
  );
  final encodedKey = base64Encode(key);
  final sharedContext = DecryptReports.createContext(key);
  final payload = _createBenchmarkPayload(sharedContext);

  await _runBatch(payload, encodedKey, sharedContext, _reportCount);
  await _runBatch(payload, encodedKey, null, _reportCount);

  final reusedContextTimes = <int>[];
  final recreatedContextTimes = <int>[];
  for (var repetition = 0; repetition < _repetitions; repetition++) {
    final firstIsReused = repetition.isEven;
    final first = await _measure(
      payload,
      encodedKey,
      firstIsReused ? sharedContext : null,
    );
    final second = await _measure(
      payload,
      encodedKey,
      firstIsReused ? null : sharedContext,
    );
    if (firstIsReused) {
      reusedContextTimes.add(first);
      recreatedContextTimes.add(second);
    } else {
      recreatedContextTimes.add(first);
      reusedContextTimes.add(second);
    }
  }

  final reusedMedian = _median(reusedContextTimes);
  final recreatedMedian = _median(recreatedContextTimes);
  final improvement = (recreatedMedian - reusedMedian) / recreatedMedian * 100;
  final speedup = recreatedMedian / reusedMedian;
  final backend = _usingRustWasm ? 'Rust WASM' : 'Pointy Castle';
  final output = 'Release crypto benchmark [$backend] ($_reportCount reports × '
      '$_repetitions runs): reused=${reusedMedian.toStringAsFixed(1)} µs/report, '
      'recreated=${recreatedMedian.toStringAsFixed(1)} µs/report, '
      'improvement=${improvement.toStringAsFixed(2)}%, '
      'speedup=${speedup.toStringAsFixed(3)}x';

  web.console.log(output.toJS);
  web.document.title = output;
}

Future<int> _measure(
  Uint8List payload,
  String encodedKey,
  DecryptReportsContext? context,
) async {
  final stopwatch = Stopwatch()..start();
  await _runBatch(payload, encodedKey, context, _reportCount);
  stopwatch.stop();
  return stopwatch.elapsedMicroseconds ~/ _reportCount;
}

Future<void> _runBatch(
  Uint8List payload,
  String encodedKey,
  DecryptReportsContext? context,
  int count,
) async {
  for (var index = 0; index < count; index++) {
    final decrypted = await DecryptReports.decryptReport(
      FindMyReport(
        Uint8List.fromList(payload),
        'benchmark-report',
        200,
      ),
      key: context == null ? base64Decode(encodedKey) : null,
      context: context,
    );
    if (decrypted.latitude != 37.7749 || decrypted.longitude != -122.4194) {
      throw StateError('Benchmark report decrypted to unexpected coordinates');
    }
  }
}

Uint8List _createBenchmarkPayload(DecryptReportsContext context) {
  final curve = ECCurve_secp224r1();
  final ephemeralPublicKey = curve.G * BigInt.from(2);
  final ephemeralKey = ephemeralPublicKey!.getEncoded(false);
  final payload = Uint8List(88);
  final sharedPoint =
      curve.curve.decodePoint(ephemeralKey)! * context.privateKey.d;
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
    ..update(ephemeralKey, 0, ephemeralKey.lengthInBytes);
  final derivedKey = Uint8List(digest.digestSize);
  digest.doFinal(derivedKey, 0);

  final plaintext = Uint8List(10);
  final plaintextData = ByteData.sublistView(plaintext)
    ..setInt32(0, 377749000, Endian.big)
    ..setInt32(4, -1224194000, Endian.big)
    ..setUint8(8, 50)
    ..setUint8(9, 1);
  final cipherTextAndTag = GCMBlockCipher(AESEngine())
    ..init(
      true,
      AEADParameters(
        KeyParameter(derivedKey.sublist(0, 16)),
        128,
        derivedKey.sublist(16),
        Uint8List(0),
      ),
    );
  final encryptedPayload =
      cipherTextAndTag.process(plaintextData.buffer.asUint8List());

  payload
    ..[3] = 1
    ..[4] = 1
    ..setRange(5, 62, ephemeralKey)
    ..setRange(62, payload.length, encryptedPayload);
  return payload;
}

int _median(List<int> values) {
  final sorted = List<int>.from(values)..sort();
  return sorted[sorted.length ~/ 2];
}
