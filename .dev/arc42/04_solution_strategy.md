# 4. Solution Strategy

## 4.1 Separation into three runtime areas

The solution deliberately separates responsibilities:

1. **Tracker:** Minimal, power-optimized BLE firmware with rotating
   advertisement keys.
2. **Endpoint:** Server-side integration with Apple, authentication and
   time-based report filtering.
3. **Client:** Key management, decryption, validation, history and user
   interface.

This means private keys do not need to be stored on the endpoint, and the
endpoint can run independently of the frontend as a Docker service.

## 4.2 Key and data flow

- `generate_keys.py` generates private keys on the administration machine.
- The binary keyfile is embedded into the firmware.
- The device JSON or manual input is imported into the application.
- Private keys are stored in client secure storage.
- The client sends only hashed advertisement keys to the endpoint.
- The endpoint queries encrypted reports; the client decrypts them.

## 4.3 Persistence strategy

The endpoint uses a mounted Docker data directory. The application stores
accessories and the limited location history locally; history is limited to
seven days. Stored hashes are used during loading to skip already processed
reports.

## 4.4 Build and delivery strategy

GitHub Actions builds Docker images, Android/Web artifacts and ESP32/nRF5x
firmware in parallel. Releases bundle the generated artifacts. Versions are
synchronized from the `version` file.
