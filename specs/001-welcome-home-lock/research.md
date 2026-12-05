# Research
| Topic | Finding (source: package cache) | Decision |
|---|---|---|
| local_auth 3.0.2 | needs `FlutterFragmentActivity`, `USE_BIOMETRIC`, AppCompat launch theme; throws `LocalAuthException` with codes | use `biometricOnly: true`; any exception or false = "not recognised" |
| local_auth_android 2.3.1, flutter_secure_storage 11.2.0 | minSdk 24 | confirm Flutter default at build |
| flutter_secure_storage `resetOnError` | default `true` | set `false` |
| darwin plugins | iOS 13.0 minimum | no change to 15.0 |
| PBKDF2 | `cryptography` provides it in pure Dart | run in a background isolate; iterations injectable for tests |
