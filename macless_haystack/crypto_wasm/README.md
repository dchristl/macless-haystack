# Find My WebAssembly decryptor

The compiled browser module is checked in at
`../web/crypto/findmy_decrypt_wasm.wasm`. The IDE run configuration and CI use
that artifact directly; normal app starts and CI web builds do not compile it.

After changing the Rust implementation, regenerate the artifact from
`macless_haystack/`:

```bash
rustup target add wasm32-unknown-unknown
cargo build --locked --manifest-path crypto_wasm/Cargo.toml \
  --release --target wasm32-unknown-unknown
mkdir -p web/crypto
cp crypto_wasm/target/wasm32-unknown-unknown/release/findmy_decrypt_wasm.wasm \
  web/crypto/findmy_decrypt_wasm.wasm
```

Commit the updated Rust sources and generated `.wasm` together. `cargo test
--locked --manifest-path crypto_wasm/Cargo.toml` runs the Rust correctness test
without rebuilding the browser artifact.
