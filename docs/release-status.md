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
- This is local verification only. Build 11 was not uploaded, App Store Connect metadata was not changed, and the physical-device and external-beta gates below remain open.
- The next replacement candidate is **build 13** so it cannot collide with completed build 12. The current code passed 222 simulator test cases with zero failures, including all 18 UI tests, plus Release analysis and Xcode archive/store validation. The matching archive is `DC Pulse 2026-08-12, 9.43 AM.xcarchive`; it was not uploaded.
- The archive metadata, privacy manifest, entitlements, and embedded version/build checks pass, but local signature verification reports `CSSMERR_TP_NOT_TRUSTED` and `security find-identity` currently reports no valid code-signing identities. Treat signing trust as a manual distribution blocker; no keychain, certificate, provisioning, or project-signing settings were changed.

## Immediate gate

1. Continue release engineering without treating App Store Connect availability as a prerequisite.
2. At the next distribution checkpoint, choose build 12 or a later verified replacement and install it on a physical iPhone.
3. Assign the selected candidate to the intended external testing group after any required Beta App Review approval.
4. Run the focused external soak covering correctness, performance, migration, navigation, accessibility, location behavior, Map density, watched items, alerts, photo input, and official handoffs.
5. Triage external findings before selecting a build for public App Review.

Any replacement for build 12 must use build 13 or higher. Signing, capabilities, entitlements, bundle identifiers, certificates, provisioning, and Apple-account configuration remain manually controlled and must not be changed without explicit approval.

## Capability gate

Background App Refresh remains planned. `BGTaskScheduler` registration and Background Modes/background fetch require explicit approval before implementation.

For active engineering priorities, see the [ranked roadmap](roadmap.md). For completed delivery history, see [release history](release-history.md). For distribution steps, see the [TestFlight checklist](testflight-release.md).
