# Awesome Mobile Security Agent Skills

[![Agent Skills](https://img.shields.io/badge/Agent-Skills-blue?style=flat&logo=github)](https://agentskills.io)
[![Security](https://img.shields.io/badge/Mobile-Security-critical?style=flat&logo=owasp)](https://owasp.org/www-project-mobile-app-security/)
[![OWASP MASVS](https://img.shields.io/badge/OWASP-MASVS-orange?style=flat&logo=owasp)](https://mas.owasp.org/MASVS/)
[![License: MIT](https://img.shields.io/badge/Code-MIT-green?style=flat)](LICENSE-CODE)
[![License: CC BY 4.0](https://img.shields.io/badge/Docs-CC%20BY%204.0-lightgrey?style=flat)](LICENSE-DOCS)

A collection of **20 agent skills** that give AI coding assistants (GitHub Copilot, Claude, Gemini, Cursor, etc.) expert-level knowledge of modern mobile application security across iOS, Android, Flutter, and React Native.

Loaded on demand through `SKILL.md`, these topics help the agent apply MASVS-aligned defaults, avoids common footguns (hard-coded secrets, disabled TLS, world-readable storage), and ships code that passes review.

> Learn more about the Agent Skills standard at [agentskills.io](https://agentskills.io).

---

## Why use this

- **Platform-aware defaults** -- Android Keystore, iOS Keychain, StrongBox/SE, Secure Enclave, and their cross-platform wrappers covered as first-class.
- **MASVS-aligned** -- each skill maps to OWASP MASVS v2 controls (MASVS-STORAGE, MASVS-CRYPTO, MASVS-AUTH, MASVS-NETWORK, MASVS-PLATFORM, MASVS-CODE, MASVS-RESILIENCE, MASVS-PRIVACY).
- **Pragmatic, not paranoid** -- skills explain where RASP, jailbreak detection, and obfuscation actually help and where they don't.
- **Actionable checklists** -- every skill ends with a verification checklist the agent can self-audit against.

---

## How it works

The `Agent.md` file is the foundation. Every AI agent reads it first to understand your security conventions. Individual skills layer on top for specific tasks.

```text
       ┌───────────────────────────────────────────┐
       │                  Agent.md                 │
       │     (read by all AI agents implicitly)    │
       └─────────────────────┬─────────────────────┘
                             │
     ┌──────────┬────────────┼────────────┬──────────┐
     ▼          ▼            ▼            ▼          ▼
┌─────────┐ ┌───────┐ ┌───────────┐ ┌─────────┐ ┌──────────┐
│ Storage │ │ Auth  │ │  Network  │ │  Code   │ │ Privacy  │
├─────────┤ ├───────┤ ├───────────┤ ├─────────┤ ├──────────┤
│keystore │ │oauth  │ │tls-pin    │ │obfusc.  │ │ by-design│
│secure-  │ │tokens │ │app-attest │ │anti-    │ │ consent  │
│ storage │ │biometr│ │mitm       │ │ tamper  │ │ gdpr     │
│sqlcipher│ │mfa    │ │           │ │rootjail │ │          │
└─────────┘ └───────┘ └───────────┘ └─────────┘ └──────────┘
```

---

## Available Skills

All skills live in `skills/<category>/<skill-name>/SKILL.md`.

### Storage

| Skill | What it covers |
|-------|----------------|
| [Secure Storage](skills/storage/secure-storage/SKILL.md) | EncryptedSharedPreferences / Tink, iOS Keychain, `flutter_secure_storage`, `react-native-keychain` |
| [Keystore & Keychain](skills/storage/keystore-keychain/SKILL.md) | Android Keystore (StrongBox / TEE), iOS Keychain access control, biometric-gated keys |
| [Encrypted Databases](skills/storage/encrypted-databases/SKILL.md) | SQLCipher, Room + `EncryptedFile`, Realm encryption |

### Authentication

| Skill | What it covers |
|-------|----------------|
| [OAuth on Mobile](skills/auth/oauth-mobile/SKILL.md) | OAuth 2.1 + PKCE, redirect URIs, AppAuth libraries |
| [Token Storage & Rotation](skills/auth/token-storage/SKILL.md) | Access / refresh token handling, rotation, revocation |
| [Biometric Auth](skills/auth/biometric-auth/SKILL.md) | `BiometricPrompt`, `LAContext`, keys gated by biometry |
| [MFA on Mobile](skills/auth/mfa-on-mobile/SKILL.md) | TOTP, push-based MFA, recovery UX |

### Network

| Skill | What it covers |
|-------|----------------|
| [TLS Certificate Pinning](skills/network/tls-pinning/SKILL.md) | Pin sets, backup pins, kill switch; OkHttp / URLSession / Dio / TrustKit |
| [API Abuse Protection](skills/network/api-abuse-protection/SKILL.md) | App Attest, Play Integrity, device binding |
| [MITM Prevention](skills/network/mitm-prevention/SKILL.md) | User CA posture on newer Android / iOS, cleartext traffic |

### Code Protection

| Skill | What it covers |
|-------|----------------|
| [Code Obfuscation](skills/code/code-obfuscation/SKILL.md) | R8, SwiftShield (limitations), ProGuard rules hygiene |
| [Anti-Tampering](skills/code/anti-tampering/SKILL.md) | Signature checks, RASP pros/cons, realistic ROI |
| [Root / Jailbreak Detection](skills/code/root-jailbreak-detection/SKILL.md) | Signals, not silver bullets; business policies |

### Secrets

| Skill | What it covers |
|-------|----------------|
| [Secrets Management](skills/secrets/secrets-management/SKILL.md) | No secrets in client; config server, App Check |
| [Build-Time Secrets](skills/secrets/build-time-secrets/SKILL.md) | gitleaks, `.gitignore` discipline, CI secret scopes |

### Privacy

| Skill | What it covers |
|-------|----------------|
| [Privacy by Design](skills/privacy/privacy-by-design/SKILL.md) | Data minimization, purpose binding, consent |
| [Consent Management](skills/privacy/consent-management/SKILL.md) | iOS ATT, Android User Messaging Platform (GDPR / CCPA) |

### Vulnerability Management

| Skill | What it covers |
|-------|----------------|
| [OWASP MASVS Alignment](skills/vuln/mobile-owasp-masvs/SKILL.md) | MASVS v2 controls mapped to practical checks |
| [Dependency Scanning](skills/vuln/dependency-scanning/SKILL.md) | Gradle Versions, Snyk, Dependabot, CocoaPods Audit |

### Compliance

| Skill | What it covers |
|-------|----------------|
| [GDPR on Mobile](skills/compliance/gdpr-mobile/SKILL.md) | Lawful basis, DSAR flows, deletion on request |

---

## License

Dual-licensed:

- **Code** (snippets, configs, scripts) -- [MIT](LICENSE-CODE)
- **Documentation** (SKILL.md, README, Agent.md) -- [CC BY 4.0](LICENSE-DOCS)

See [LICENSE](LICENSE) for details.
