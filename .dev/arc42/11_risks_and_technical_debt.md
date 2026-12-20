# 11. Risks and Technical Debt

## 11.1 Risks

| Risk | Impact | Mitigation / status |
| --- | --- | --- |
| Dependency on Apple Find My and CoreADI | Changes or outages prevent retrieval/registration | Document versions and authentication paths; external dependency remains |
| Proprietary CoreADI | Endpoint build cannot be reproduced freely | Provide the library outside the repository |
| Unencrypted endpoint default | Credentials and reports may be exposed on the network | Configure HTTPS and Basic Auth for untrusted networks |
| Firmware board dependency | The wrong image may make a device unusable | Check board, pinout and flash instructions beforehand |
| Browser CORS | The Web client cannot reach the endpoint | Configure HTTPS/CORS correctly; the endpoint currently allows all origins |
| Rust `p224` crypto is unaudited | An implementation flaw could affect report confidentiality or integrity | Pointy Castle fallback and tampered-tag tests; audit before broader adoption |

## 11.2 Identified technical debt

- On non-Web platforms, `ReportsFetcher` accepts every TLS certificate through
  `badCertificateCallback`. This simplifies self-signed certificates but
  weakens transport security.
- The endpoint uses `Access-Control-Allow-Origin: *`; together with a publicly
  reachable service, this increases the attack surface.
- The endpoint processes JSON and Authorization headers without fully robust
  input validation; malformed requests can produce server-side errors.
- `AccessoryRegistry` combines persistence, networking, the decryption
  workflow and UI notifications. This simplifies the current flow but makes
  isolated testing and evolution harder.
- The Docker container updates source code at startup through `updateRepo`.
  A running container is therefore not necessarily byte-for-byte tied to its
  build artifact.
- According to the firmware README, nRF52 support is less thoroughly tested
  than nRF51 support.

## 11.3 Improvement options

1. Accept TLS certificates only after an explicit trust decision.
2. Restrict CORS to known frontend origins.
3. Validate request schemas, size limits and authentication parsing centrally.
4. Extract report fetching, key access and history persistence from
   `AccessoryRegistry` into testable services.
5. Pin the container to immutable, signed source versions.
