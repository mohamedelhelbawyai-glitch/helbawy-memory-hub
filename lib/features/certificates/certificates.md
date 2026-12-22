# certificates

## Purpose
The owner keeps certificates with their details and one attached file. They are permanent records on the device, not a cache. Spec: `specs/002-certificates/`.

## Flows
- Home row -> list (`/certificates`), newest issue date first, with a status badge and the file type.
- Add (`/certificates/new`, no tabs): validation on Save, attach from Files, Gallery or Camera (PDF, JPG, PNG, up to 20 MB), discard confirmation, out-of-storage banner. Saving returns to the list with "Saved".
- Detail (`/certificates/:id`): every filled value, file preview, share of the file only, verification link in the browser.
- Viewer (`/certificates/:id/file`, no tabs): image with pinch zoom, or all PDF pages with "Page n of N".

- Edit (`/certificates/:id/edit`, no tabs): the same form, pre-filled; Loading, not-found and load-error states. Saving returns to the detail screen with "Saved". Back and Cancel are blocked while a save runs.
- Delete: from the detail screen, or by swiping a row toward the start side (screen readers get the same action), after a confirmation. The certificate and its file stay stored, marked as deleted.
- Undo: offered for 5 seconds wherever the owner is, only while unlocked. It opens the detail screen from Home, Settings, the list or a detail screen; on the form, viewer or PIN screens it only restores (approved deviation from CE-05.3). A failed Undo is offered again for 5 seconds.
- Reset erases all certificates and files, deleted ones included, and withdraws a pending Undo.

## State holders
| Holder | Role |
|---|---|
| `CertificatesListCubit` | the list; reloads on repository changes |
| `CertificateDetailCubit` | one certificate, share, link, unreadable file |
| `CertificateViewerCubit` | the full screen file |
| `CertificateFormBloc` | a new or edited certificate: load, fields, tags, attach, save, dirty tracking; discards staged files when closed |
| `CertificateDeletionCubit` | delete, the 5 second offer, Undo; app-wide, provided by `MyHubApp` |

## Decisions
- Status and day counts are worked out from calendar dates (`CertificateStatus.daysBetween` delegates to `lib/core/calendar_date.dart`, shared with Goals); `TodayBuilder` refreshes them.
- A save with a file is crash safe: list the final path in `file_cleanup`, move, write rows and unlist in one transaction.
- A damaged or lost database shows the load error, never the empty state, and the file is kept.
- An edit changes stored files only when the save succeeds; the replaced file is listed for removal in the same transaction and deleted after it.
- The Undo snack bar lives in `lib/app/app_undo_listener.dart`, shared with Notes, Goals and Skills. Messages show one at a time, and a new delete in any area withdraws the others' offers; Undo returns, for the time left, after a message that replaced it. `AppGate` clears messages on lock.
- Pickers' copies are deleted only when they are inside the transient directory.
- `CertificatePdfViews` is the seam for PDF drawing, which needs a device.
- Arabic uses Western digits: `useWesternDigits()` in `lib/app/app_locale.dart`.
- Skills links to certificates through `shared/certificate_lookup/` (`CertificateLookup`, implemented here by the additive adapter `CertificateLookupImpl` over the certificate repository, WI-0006). The links are stored by Skills (`skill_certificates`); deleting or restoring a certificate writes nothing to skills, and the certificate screens are unchanged and do not show skills.

## Layers
- `domain/`: entities, repository interfaces, one use case per action.
- `data/`: row model, SQL datasource, picker, share and link gateways, repositories, `CertificateCount`, `CertificateLookupImpl`.
- `presentation/`: `bloc/`, `pages/`, `widgets/`.

## Depends on
`core/`, `handlers/database/`, `handlers/file_store_handler.dart`, `shared/local_data/`, `shared/certificate_count/`, `shared/certificate_lookup/` (implemented for Skills), `shared/link_opener/` and `shared/utils/` (promoted from this feature for Notes), shared widgets (`SwipeToDelete`, `TagEditor`, `AppTextInput`, `ItemGone` and others, also promoted), `TodayBuilder`, `LabelledSection` and `AppDateInput` (moved to `lib/shared/widgets/` for Goals), `core/calendar_date.dart`, `navigation/app_routes.dart`.

## Status
Slices A and B of WI-0003 built. Pickers, camera denial, share sheet, PDF rendering, swipe, Undo timing across a real suspend and the bundled SQLite at run time are pending device QA.

## Search, filter, sort, tags and favorite (WI-0006)
- The list has search (title, issuer, tags), the shared "Filter and sort" sheet (Title, Created, Updated, Expiry date with none last; Status: Active, Expiring soon, Expired; Favorites only; Tags), chips and "No matches" (`CertificateListQuery`). The chosen sort is kept on the device.
- Migration 4 added `certificates.is_favorite`; the detail screen has a star (`SetCertificateFavorite`, never changes Updated at). Favorites show on Home.
- Tags are suggested from every type and every tag opens the tag results page.
- Delete moves a certificate to Recently Deleted for 30 days (Settings); its file is erased only when it is erased for good.
