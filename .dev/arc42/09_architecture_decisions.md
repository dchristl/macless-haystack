# 9. Architecture Decisions

## ADR-1: Private keys are processed in the client

**Decision:** The endpoint receives hashed advertisement keys and encrypted
reports; decryption and private keys remain in the client.

**Rationale:** The server-side service does not need to manage private tracker
keys. The client controls cryptographic processing and local persistence.

**Consequence:** Every client must have the corresponding private keys. Losing
the secure storage contents prevents decryption.

## ADR-2: A lightweight HTTP endpoint instead of a persistent domain database

**Decision:** The endpoint serves queries directly from the Apple service and
primarily persists configuration and authentication state.

**Rationale:** This reduces operational effort and avoids a second server-side
copy of location data.

**Consequence:** Availability and freshness depend on Apple; caching and
multi-user functions are not centralized.

## ADR-3: Flutter for multiple client platforms

**Decision:** Android, Linux and Web are built from one Dart codebase.

**Rationale:** Shared UI, key and domain logic reduces platform-specific
duplication.

**Consequence:** Plugin and browser differences must be handled at platform
boundaries.

## ADR-4: Rotating advertisement keys

**Decision:** Firmware uses multiple keys and rotates them periodically.

**Rationale:** A permanently visible Bluetooth address or static key would
reduce privacy; the README describes rotation as intentional behavior.

**Consequence:** The device JSON and firmware keyfile must come from the same
key generation run.

## ADR-5: Seven-day history in the client

**Decision:** Local history and deduplication hashes are limited to a seven-day
window.

**Rationale:** Storage use and the privacy scope remain limited.

**Consequence:** Older locations are no longer available in the client.

## ADR-6: Rust WebAssembly crypto for Flutter Dart-WASM builds

**Decision:** Use a separately loadable Rust WASM module for secp224r1 ECDH,
SHA-256 key derivation and AES-GCM when Flutter runs the Dart-WASM build.
Retain Pointy Castle for JavaScript and non-WASM targets.

**Rationale:** Release benchmarking with the same valid report fixture showed
about 40× lower per-report crypto time than Pointy Castle in Flutter WASM.
Keeping Pointy Castle provides a fallback for JavaScript builds and platforms
outside this web-specific integration.

**Consequences:** CI must build and package the Rust module for
`wasm32-unknown-unknown`. The crypto operation remains client-side. The
performance result is a local synthetic benchmark, and the Rust `p224`
implementation has not received an independent security audit.
