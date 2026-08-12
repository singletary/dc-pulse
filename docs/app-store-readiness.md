# App Store readiness

## Scope

This is the operational readiness checklist for TestFlight and App Review. Current build availability lives in [release status](release-status.md); copy-ready product metadata, privacy answers, review notes, and screenshots live in [App Store listing](app-store-listing.md).

- Display name: **DC Pulse**
- Bundle identifier: `com.dcpulseapp.DCPulse`
- Marketing version: `1.0`
- Supported device family: iPhone
- Location permission: When In Use only
- Camera permission: requested only when the person chooses **Take Photo** in the 311 draft flow
- Authentication, advertising, analytics SDKs, and custom backend: none
- Non-exempt encryption: none; the app uses Apple-provided networking and declares this in its Info.plist

Signing, capabilities, entitlements, bundle identifiers, and Apple-account configuration require explicit approval before changes.

## Optional external-beta feedback

- External testing may provide additional feedback on location recovery, map coverage/loading, coherent status-scoped Near You totals, expanded category summary, alert preferences, watch archival, copy actions, Photos/Camera behavior, followed-place navigation, and lifecycle-history migration, but it is not required before public App Store review.
- Triage any correctness, performance, crash, navigation, accessibility, or public-data reliability issue that is actually reported.
- Keep restaurant inspection language data-gated until a nearby report map is backed by a dependable, reviewed source.

The copy-ready listing, review notes, privacy recommendation, and screenshot sequence are maintained in [App Store listing](app-store-listing.md); reproducible 6.9- and 6.5-inch assets live in `marketing/app-store`.

Run `scripts/audit-release-assets.sh` before selecting a candidate. It verifies the production icon, both screenshot-size sets, source privacy manifest, offline About attribution/disclosure, and live marketing/privacy/support pages. Run `scripts/audit-live-arcgis-schemas.sh` separately for the three public-data contracts. These checks do not create an archive, upload a build, or mutate App Store Connect.

Run `scripts/audit-app-store-listing.swift` after changing product-page or review copy. It enforces Apple's field limits, secure first-party URLs, required privacy/independence statements, and placeholder removal. Screenshot auditing also requires the exact ordered filenames, PNG encoding, RGB color space, expected dimensions, and no alpha channel.

Run `scripts/audit-app-store-submission.swift` before entering App Store Connect answers. It validates the structured [submission packet](app-store-submission.md) for candidate build selection, the current age-rating questionnaire including social-media capability, App Privacy, export compliance, private review-contact handling, categories, territory, and manual release. It also cross-checks the app target's Debug/Release version, build, bundle ID, display name, encryption declaration, source privacy manifest, and listing copy.

After creating an archive, run `scripts/audit-release-archive.sh <archive-path> <build-number>`. It verifies the archived version/build, bundle identity, platform and iPhone family, permission copy, encryption declaration, privacy manifest, entitlements, and code signature. A development-signed Organizer archive is reported explicitly; the App Store export must re-sign it, and the exported product/privacy report still require review at the distribution checkpoint.

## Privacy behavior and draft disclosure

DC Pulse does not use tracking or advertising and does not operate a backend. Home, followed places, watched items, preferences, cached results, and normalized trend observations remain in the app's on-device storage. Map cache payloads may contain the searched coordinate and returned public records; they use iOS file protection, remain bounded by age/count/size, and are removed when iOS purges caches or the app is deleted.

Local Apple signposts support developer-run Map performance measurements while the app is attached to Instruments. Their coarse metadata contains operational labels and counts only; it excludes coordinates, addresses, saved-place names, record identifiers, query URLs, and device/account identifiers. DC Pulse does not upload these signposts, write them to app storage, or operate a diagnostics service, so they do not change the **Developer analytics or diagnostics collection: None** assessment.

When a person searches near their current location or a selected place, the search coordinate, radius, time range, and ArcGIS query are sent directly to the relevant DC government ArcGIS Feature Service to return nearby public records. DC Pulse does not send a device identifier, account identifier, saved “Home” label, or contact information with that query. The privacy policy must describe this transient third-party service request and link to the applicable DC privacy information.

For a photo-first 311 draft, image classification runs on-device with Apple's Vision framework. DC Pulse does not read embedded GPS metadata; it uses the phone's current DC location only when location access is available, with manual address entry as the fallback. The image and draft remain local until the person explicitly continues to the official DC 311 portal; DC Pulse does not submit or upload the photo itself. The reviewed text draft is written to the system pasteboard only when the person taps **Continue in DC 311**.

Based on the current implementation:

- Tracking: **No**
- Data linked to the user by DC Pulse: **None**
- Data used for advertising: **None**
- Developer analytics or diagnostics collection: **None**
- Precise location stored on-device: **Yes, for saved places and bounded cached search contexts**
- Precise/search location transmitted to DC ArcGIS to service a nearby-data request: **Yes**
- Selected 311 draft photo uploaded by DC Pulse: **No**
- On-device photo classification: **Yes, only after explicit photo selection or capture**

App Store Connect answers must be re-audited immediately before submission against the published privacy policy and any new SDK, backend, diagnostics, or notification implementation.

## Privacy manifest

`PrivacyInfo.xcprivacy` declares:

- no tracking,
- no data collected by the app developer,
- `NSPrivacyAccessedAPICategoryUserDefaults` with approved reason `CA92.1` for app-only preferences and legacy cache migration.

Generate and review the archive privacy report for every replacement upload and for the final App Review build; reconcile it with App Store Connect before distribution.

## Public URLs

- Privacy policy: `https://dcpulseapp.com/#privacy`
- Support page: `https://dcpulseapp.com/#support`
- Marketing page: `https://dcpulseapp.com`

The privacy policy should explain location use, direct DC ArcGIS requests, on-device Home/follow/watch storage, retention controls, notification behavior, and how deleting the app removes local data.

## Optional physical-device observations

The account owner accepts unreported device behavior as working for version 1.0. These checks can still produce useful follow-up feedback, but none blocks archive selection or public App Review unless a specific defect is reported.

- Location: allow, deny, approximate location, out-of-DC location, and Settings recovery.
- Notifications: allow, deny, manual watched-item check, foreground banner, and notification tap routing.
- Notification privacy: confirm system alert previews omit street addresses while the private in-app inbox retains the record context.
- Appearance: Light/Dark Mode, large accessibility text, Reduce Motion, and VoiceOver.
- Networking: Wi-Fi, cellular, airplane mode, slow connection, and recovery after returning online.
- Persistence: cold launch, reinstall expectations, Home/follow/watch retention, and cache expiration.
- External handoffs: X native composer, DC 311, DOB violation form, and DDOT/DC 311 reporting.
- Trust and attribution: verify About links, installed version/build, offline MIT terms, public-data credits, and independent-app disclaimer.
- Camera/photo draft: camera permission, Photos picker, location permission/denial, current-location fallback, manual address, and official-portal handoff.
- Release: archive validation, privacy report review, TestFlight install, and crash-free smoke test.

The current minimum deployment target is iOS 26.5. Lowering it would broaden device support, but requires a separate compatibility pass because the app uses current MapKit and geocoding APIs. Do not change it as part of routine release preparation.
