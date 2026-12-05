# Contracts: interfaces and state

## Domain

In `lib/features/certificates/domain/` unless noted.

```dart
// lib/shared/certificate_count/domain/
abstract interface class CertificateCount {
  Stream<Result<int>> watch(); // current value, then after each change; failure: storageUnreadable; retry = listen again
}

abstract interface class CertificateRepository {
  Stream<void> get changes;
  Future<Result<List<Certificate>>> list();           // visible, ordered
  Future<Result<int>> count();
  Future<Result<CertificateDetail>> find(int id);     // certificate + FileCondition; deleted or absent: notFound
  Future<Result<int>> create(CertificateDraft draft);
  Future<Result<void>> update(int id, CertificateDraft draft);   // sets updatedAt
  Future<Result<void>> delete(int id);
  Future<Result<void>> restore(int id);
}

abstract interface class AttachmentRepository {
  Future<Result<AttachOutcome>> attach(AttachSource source); // files, gallery, camera
  Future<void> discard(StagedFile file);
}
// AttachOutcome: attached(StagedFile) | cancelled | tooLarge | badType

abstract interface class CertificateSharing { Future<Result<void>> share(String path, CertificateFileKind kind, ShareOrigin? origin); }
abstract interface class LinkOpener { Future<Result<void>> open(Uri link); }
abstract interface class LocalData { Future<Result<void>> eraseAll(); }        // shared/local_data
```

Use cases (one each): `LoadCertificates`, `GetCertificate`, `WatchCertificates`, `ValidateCertificate`, `AttachFile`, `DiscardAttachment`, `SaveNewCertificate`, `UpdateCertificate`, `DeleteCertificate`, `RestoreCertificate`, `ShareCertificateFile`, `OpenVerificationLink`. Home uses `CertificateCount` directly; the feature's data implements it over `CertificateRepository`. `ShareOrigin` is a domain value, not a Flutter `Rect`. Gateways for pickers, share and link wrap the plugins so tests replace them in `registerDependencies`.

`FailureKind`: `storageUnreadable` (reads), `saveFailed`, `storageFull` (save), `permissionDenied` (camera: `camera_access_denied`), `notFound`, `actionFailed` (share, link), `resetFailed`.

## State holders

| Holder | States | Events / methods |
|---|---|---|
| `HomeCertificatesCubit` | Initial, Loading, Empty, Loaded(count), Error | `load()` (subscribes to `CertificateCount.watch`) |
| `CertificatesListCubit` | Initial, Loading, Empty, Loaded(items), Error | `load()`; reload on change keeps current rows until the result |
| `CertificateDetailCubit` | Initial, Loading, Loaded(detail, actionFailureCount), NotFound, Error | `load()`, `share(origin)`, `openLink()`, `reportUnreadable()` (preview failed to render: file becomes `unavailable`, Share is removed, CE-03.E6) |
| `CertificateViewerCubit` | Loading, Ready(kind, path), Unreadable, NotFound, Error | `load()`, `reportUnreadable()` |
| `CertificateFormBloc` | Loading, Editing(draft, fieldErrors, attachError, isAttaching, isSaving, saveFailure, isDirty), Saved, NotFound, LoadError | start(new or id), field changed, tag added/removed, attach(source), file removed, save |
| `CertificateDeletionCubit` | Idle, Pending(id, deadline, undoFailureCount), Restored(id), deleteFailureCount carried | `delete(id)`, `undo()`, `expire()`, `clear()` |

Errors follow the existing error-state fields (`message`, `exception`, `stackTrace`, `isRetryable`).

Invariants: Save is ignored while attaching or saving (D29). `isDirty` compares draft with the opening draft; the uncommitted tag text does not count (D16). After a first Save attempt, field errors update as fields change. Closing the form bloc discards staged files, including one whose attach finishes after close. Subscriptions and timers are cancelled in `close`.

## Platform channel

`com.helbawy.my_hub/device`: `hasInstallMarker` returns bool; `createInstallMarker` returns null. Errors propagate (lock load fails closed). Domain interface `InstallMarker` in `shared/security/domain/repositories/`; handler-backed implementation in `device_gateways.dart`.

## DI order

handlers (`AppDatabase`, `FileStore`, `DeviceMarkerHandler`) -> repositories, `CertificateCount` and gateways -> use cases -> holders. `registerDependencies` gains optional replacements for the certificate repository, attachment repository, certificate count, sharing, link opener, local data and install marker.
