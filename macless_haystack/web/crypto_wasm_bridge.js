(() => {
  let exports;
  let initialization;

  async function initialize() {
    if (!initialization) {
      initialization = (async () => {
        const wasmUrl = new URL('crypto/findmy_decrypt_wasm.wasm', document.baseURI);
        const response = await fetch(wasmUrl);
        if (!response.ok) {
          throw new Error(`Failed to load report decryptor: HTTP ${response.status}`);
        }
        const { instance } = await WebAssembly.instantiate(await response.arrayBuffer(), {});
        exports = instance.exports;
        for (const name of ['memory', 'alloc_buffer', 'free_buffer', 'decrypt_report']) {
          if (!(name in exports)) {
            throw new Error(`Report decryptor is missing export: ${name}`);
          }
        }
      })().catch((error) => {
        initialization = undefined;
        throw error;
      });
    }
    return initialization;
  }

  function decryptReport(privateKey, payload) {
    if (!exports) {
      throw new Error('Report decryptor has not been initialized');
    }

    const outputLength = 10;
    const keyPointer = exports.alloc_buffer(privateKey.length);
    const payloadPointer = exports.alloc_buffer(payload.length);
    const outputPointer = exports.alloc_buffer(outputLength);
    try {
      new Uint8Array(exports.memory.buffer, keyPointer, privateKey.length).set(privateKey);
      new Uint8Array(exports.memory.buffer, payloadPointer, payload.length).set(payload);
      const status = exports.decrypt_report(
        keyPointer,
        privateKey.length,
        payloadPointer,
        payload.length,
        outputPointer,
        outputLength,
      );
      if (status !== 0) {
        throw new Error(`Report decryption failed in WASM backend (status ${status})`);
      }
      return new Uint8Array(exports.memory.buffer, outputPointer, outputLength).slice();
    } finally {
      exports.free_buffer(keyPointer, privateKey.length);
      exports.free_buffer(payloadPointer, payload.length);
      exports.free_buffer(outputPointer, outputLength);
    }
  }

  globalThis.maclessFindMyCrypto = Object.freeze({ initialize, decryptReport });
})();
