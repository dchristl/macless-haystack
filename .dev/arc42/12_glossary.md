# 12. Glossary

| Term | Meaning |
| --- | --- |
| Accessory | A user-managed tracker including metadata, key reference and history |
| Advertisement key | Public key material used by firmware in BLE advertisements |
| CoreADI | Proprietary Apple component for the endpoint's current registration/authentication path |
| Endpoint | Python service that queries Find My reports and provides them to the frontend |
| Find My | Apple's network for detecting compatible devices and providing locations |
| FindMyLocationReport | A possibly decrypted location report represented in the client |
| History | Local, time-based location history of an accessory |
| Keyfile | Binary file from `generate_keys.py` containing a count and raw 28-byte firmware keys |
| `mh_data` | Persistent Docker storage used by the endpoint |
| nRF5x | Family of supported Nordic microcontrollers, especially nRF51/nRF52 |
| Report | Initially encrypted location record returned by Apple |
| Secure storage | Platform-dependent protected storage for private client keys |
| Tracker | ESP32 or nRF5x device running Macless-Haystack firmware |
