# Release status

Last updated: August 12, 2026

This is the canonical source for DC Pulse distribution state and immediate release gates. Other documents should link here instead of copying build availability that can drift.

## Distribution

- Marketing version: **1.0**
- Current build under test: **build 12**, confirmed by the account owner
- Tester-group assignment: verify only at the next distribution checkpoint; the Build Uploads screen does not establish group membership
- Latest App Store Connect upload: **build 12**, uploaded July 30, 2026 at 4:34 PM
- Build 12 upload status: **Complete**
- Public App Store: **not submitted for review**
- August 12 correction: the account owner's App Store Connect Build Uploads capture confirms builds 10, 11, and 12 all completed processing. Tester-group assignment and the external soak are separate distribution checks; they do not block ongoing engineering work.

## August 12 local candidate verification

- Release asset and privacy-manifest audit passed; the live DC 311, Building Permit, and DDOT ArcGIS schemas remain queryable and satisfy their adapter contracts.
- Release build and static analysis passed on the iPhone Simulator. The complete unit-test target and all 17 UI tests passed, including Map controls, largest accessibility text, focused VoiceOver metadata, Light/Dark Mode, and portrait/landscape launch coverage.
- Development-signing preflight passed without changing the keychain or project signing configuration. Build 11 archived successfully as `DC Pulse 2026-08-12 09.08.17.xcarchive`, and Xcode's store validation completed.
- This is local verification only. Build 11 was not uploaded and App Store Connect metadata was not changed.
- The next replacement candidate is **build 13** so it cannot collide with completed build 12. The current code passed 222 simulator test cases with zero failures, including all 18 UI tests, plus Release analysis and Xcode archive/store validation. The matching archive is `DC Pulse 2026-08-12, 9.43 AM.xcarchive`; it was not uploaded.
- The archive metadata, privacy manifest, entitlements, and embedded version/build checks pass, but local signature verification reports `CSSMERR_TP_NOT_TRUSTED` and `security find-identity` currently reports no valid code-signing identities. Treat signing trust as a manual distribution blocker; no keychain, certificate, provisioning, or project-signing settings were changed.
- The version 1.0 submission packet now locks replacement candidate build 13 and prepares the current age-rating, App Privacy, export-compliance, review, category/territory, and manual-release answers. Automated checks match them to the Xcode project, privacy manifest, and listing; entering private contact details and saving/publishing these answers in App Store Connect remain account-owner actions.
- Map release diagnostics now distinguish source timeouts from other failures, expose privacy-safe cache and request lifecycle outcomes, prove selected-radius Near You reuse without suppressing explicit/context-changed fetches, and attribute captured performance time across transport, decoding, mapping, merge, cache, and annotation phases. The current code passes 224 simulator test cases with zero failures, including all 18 UI tests.
- Notification refresh foundations now coalesce triggers, batch source identifiers, refresh a bounded recent Home region, centralize lifecycle-event filtering, disclose disabled/restricted refresh recovery in Places, and provide an injectable scheduler with expiration-safe completion and persisted retry/backoff. The current code passes all 220 unit tests and all 18 UI tests, and the Release simulator build succeeds. Live background registration and Background Modes remain disabled pending explicit approval.

## Immediate gate

1. Continue release engineering without treating App Store Connect availability as a prerequisite.
2. Resolve the non-device distribution gates, including signing trust, archive export, App Store metadata, privacy answers, export compliance, and build selection.
3. Use build 12 or a later verified replacement; any TestFlight assignment or external soak is optional and does not block public App Review.
4. Triage defects already reported by the owner and any new defects that are voluntarily reported before submission.
5. Select the release build and submit it for manual public release.

Per the account owner's August 12 release decision, physical-iPhone, cellular, Camera/Photos, notification, handoff, and other on-device validation are not release blockers. Behavior without a reported defect is accepted as working for version 1.0; a specific reported defect reopens only the affected behavior.

Any replacement for build 12 must use build 13 or higher. Signing, capabilities, entitlements, bundle identifiers, certificates, provisioning, and Apple-account configuration remain manually controlled and must not be changed without explicit approval.

## Capability gate

The injectable scheduler, system adapter, expiration handling, completion semantics, and persisted retry/backoff are implemented and locally testable. Adding the permitted task identifier, wiring live launch registration, and enabling Background Modes/background fetch require explicit approval.

For active engineering priorities, see the [ranked roadmap](roadmap.md). For completed delivery history, see [release history](release-history.md). For distribution steps, see the [TestFlight checklist](testflight-release.md).
