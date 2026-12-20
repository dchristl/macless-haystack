import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:macless_haystack/findMy/decrypt_reports.dart';
import 'package:macless_haystack/findMy/models.dart';
import 'package:pointycastle/export.dart';

void main() {
  test(
    'benchmarks reusable decryption context',
    () async {
      const reportCount = 20;
      const repetitions = 3;
      final key = Uint8List.fromList(
        List<int>.generate(28, (index) => index + 1),
      );
      final payload = _createBenchmarkPayload();
      final context = DecryptReports.createContext(key);

      // Warm up the runtime before collecting measurements.
      await _decryptReports(payload, reportCount, context: context);
      await _decryptReports(payload, reportCount, key: key);

      final reusedContextTimes = <int>[];
      final recreatedContextTimes = <int>[];
      for (var repetition = 0; repetition < repetitions; repetition++) {
        reusedContextTimes.add(await _measure(
          payload,
          reportCount,
          context: context,
        ));
        recreatedContextTimes.add(await _measure(
          payload,
          reportCount,
          key: key,
        ));
      }

      final reusedMedian = _median(reusedContextTimes);
      final recreatedMedian = _median(recreatedContextTimes);
      final improvement =
          (recreatedMedian - reusedMedian) / recreatedMedian * 100;
      final speedup = recreatedMedian / reusedMedian;

      debugPrint(
        'Decryption context benchmark: '
        'reused=$reusedMedian µs/report, '
        'recreated=$recreatedMedian µs/report, '
        'improvement=${improvement.toStringAsFixed(1)}%, '
        'speedup=${speedup.toStringAsFixed(2)}x',
      );

      expect(reusedContextTimes, hasLength(repetitions));
      expect(recreatedContextTimes, hasLength(repetitions));
    },
    skip: 'Run explicitly with --run-skipped for performance measurements.',
  );
}

Future<int> _measure(
  Uint8List payload,
  int reportCount, {
  Uint8List? key,
  DecryptReportsContext? context,
}) async {
  final stopwatch = Stopwatch()..start();
  await _decryptReports(payload, reportCount, key: key, context: context);
  stopwatch.stop();
  return stopwatch.elapsedMicroseconds ~/ reportCount;
}

Future<void> _decryptReports(
  Uint8List payload,
  int reportCount, {
  Uint8List? key,
  DecryptReportsContext? context,
}) async {
  for (var index = 0; index < reportCount; index++) {
    final report = FindMyReport(
      Uint8List.fromList(payload),
      'benchmark-report',
      200,
    );
    final decrypted = await DecryptReports.decryptReport(
      report,
      key: key,
      context: context,
    );
    expect(decrypted.latitude, isNotNull);
    expect(decrypted.longitude, isNotNull);
  }
}

Uint8List _createBenchmarkPayload() {
  final curve = ECCurve_secp224r1();
  final ephemeralPublicKey = curve.G * BigInt.from(2);
  final ephemeralKey = ephemeralPublicKey!.getEncoded(false);
  final payload = Uint8List(88);

  payload
    ..[3] = 1
    ..[4] = 1
    ..setRange(5, 62, ephemeralKey);

  for (var index = 62; index < payload.length; index++) {
    payload[index] = (index * 17) & 0xff;
  }
  return payload;
}

int _median(List<int> values) {
  final sorted = List<int>.from(values)..sort();
  return sorted[sorted.length ~/ 2];
}
