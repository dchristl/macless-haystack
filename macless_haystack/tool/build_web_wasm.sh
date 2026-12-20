#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

wasm_asset="web/crypto/findmy_decrypt_wasm.wasm"
if [ ! -s "$wasm_asset" ]; then
  echo "Rust WASM asset missing. See crypto_wasm/README.md to generate it." >&2
  exit 1
fi

flutter build web --wasm "$@"
