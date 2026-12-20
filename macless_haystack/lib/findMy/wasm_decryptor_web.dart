import 'dart:js_interop';
import 'dart:typed_data';

@JS('maclessFindMyCrypto.initialize')
external JSPromise<JSAny?> _initialize();

@JS('maclessFindMyCrypto.decryptReport')
external JSUint8Array _decryptReport(
    JSUint8Array privateKey, JSUint8Array payload);

Future<void>? _initialization;

Future<Uint8List> decryptReport(Uint8List privateKey, Uint8List payload) async {
  _initialization ??= _initialize().toDart.then<void>((_) {});
  await _initialization;
  return _decryptReport(privateKey.toJS, payload.toJS).toDart;
}
