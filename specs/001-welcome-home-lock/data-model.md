# Data Model
## Preferences (shared_preferences)
| Key | Type | Default |
|---|---|---|
| `installed` | bool | absent → first run, wipe secure storage |
| `themeMode` | `light` / `dark` / `system` | system |
| `language` | `english` / `arabic` / `system` | system |
| `welcomeFinished` | bool | false |
| `lockAfterMinutes` | 0, 1, 5, 15 | 1 |
| `lockEnabled` | bool | false |

## Secure storage
| Key | Content |
|---|---|
| `pinRecord` | JSON: salt, hash (base64), iterations |
| `biometricEnabled` | `true` / `false` |
| `attempts` | JSON: failed count, waitUntil (epoch ms, optional) |

## Rules
First PIN: delete `attempts` and `biometricEnabled`, write `pinRecord`, then `lockEnabled=true`. Change: delete `attempts`, then write `pinRecord`. Disable: delete `biometricEnabled` and `attempts`, write `lockEnabled=false`, then discard `pinRecord`. Reset: delete all secure keys first, then clear preferences and the lock marker; keep `installed`.
