# Release status

Last updated: August 12, 2026

This is the canonical source for DC Pulse distribution state and immediate release gates. Other documents should link here instead of copying build availability that can drift.

## Distribution

- Marketing version: **1.0**
- External TestFlight: **build 6**
- Internal TestFlight: **build 7**
- Latest App Store Connect upload: **build 10**, uploaded through the full testing-and-release route on July 30, 2026
- Build 10 release candidate: **uploaded; App Store Connect processing**
- Public App Store: **not submitted for review**
- August 12 verification note: App Store Connect could not be rechecked because the available browser session was not authenticated. Build 10 processing, internal physical-iPhone installation, external-group assignment, and external soak therefore remain unverified and open; no App Store Connect state was changed.

## August 12 local candidate verification

- Release asset and privacy-manifest audit passed; the live DC 311, Building Permit, and DDOT ArcGIS schemas remain queryable and satisfy their adapter contracts.
- Release build and static analysis passed on the iPhone Simulator. The complete unit-test target and all 17 UI tests passed, including Map controls, largest accessibility text, focused VoiceOver metadata, Light/Dark Mode, and portrait/landscape launch coverage.
- Development-signing preflight passed without changing the keychain or project signing configuration. Build 11 archived successfully as `DC Pulse 2026-08-12 09.08.17.xcarchive`, and Xcode's store validation completed.
- This is local verification only. Build 11 was not uploaded, App Store Connect metadata was not changed, and the physical-device and external-beta gates below remain open.

## Immediate gate

1. Wait for build 10 to finish App Store Connect processing.
2. Install build 10 on a physical iPhone and complete the internal verification pass.
3. Assign build 10 to the intended external testing group after any required Beta App Review approval.
4. Run the focused external soak covering correctness, performance, migration, navigation, accessibility, location behavior, Map density, watched items, alerts, photo input, and official handoffs.
5. Triage external findings before selecting a build for public App Review.

Any replacement for build 10 must use a higher build number. Signing, capabilities, entitlements, bundle identifiers, certificates, provisioning, and Apple-account configuration remain manually controlled and must not be changed without explicit approval.

## Capability gate

Background App Refresh remains planned. `BGTaskScheduler` registration and Background Modes/background fetch require explicit approval before implementation.

For active engineering priorities, see the [ranked roadmap](roadmap.md). For completed delivery history, see [release history](release-history.md). For distribution steps, see the [TestFlight checklist](testflight-release.md).
