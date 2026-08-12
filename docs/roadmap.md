# Ranked roadmap

This roadmap contains active work only, ordered by release value, correctness risk, and dependency. See [release status](release-status.md) for current TestFlight availability and [release history](release-history.md) for completed milestones.

## Immediate release gates — critical

- Resolve signing trust and complete archive export, App Store Connect age rating, privacy questionnaire, review contact, export compliance, build selection, and manual-release configuration.
- Triage defects already reported by the owner and any new defects voluntarily reported before submission.
- Physical-device and external-beta validation are optional and non-blocking for version 1.0. Per the owner's August 12 decision, unreported device behavior is accepted as working; a specific report reopens only that behavior.
- Keep signing, capabilities, entitlements, bundle identifiers, certificates, provisioning, and Apple-account configuration unchanged without explicit approval.
- August 12 submission-packet progress: replacement candidate build 13, the updated age-rating questionnaire (including social media), App Privacy, export compliance, review access, categories/territory, and manual release are encoded and cross-checked against the project. App Store Connect entry, private review contact, legal confirmation, build upload/selection, and submission remain account-owner actions.

## Near-term discovery TODO — P0/P1

The measurement plan, test matrix, home-screen concepts, and decision gates are maintained in [Map performance and Near You discovery](map-performance-home-discovery.md).

- [x] **P0 — Make Map loading reliable, concise, and request-efficient.** Routine status, partial-source recovery, accepted timestamps, compatible Near You result reuse, and privacy-safe request diagnostics now have deterministic coverage.
  - July 30 tester feedback completed for build 11: the persistent text below the Map filters now shows only **Last refreshed …** during normal loaded, cached, and background-refresh states. Loading-completion, cached-marker, coverage, and similar explanatory text remain hidden unless an actionable error or partial-source failure needs to be communicated. Accessible error details and recovery actions remain available when an error is present.
  - July 30 internal TestFlight follow-up reopens this presentation work at P0: reproduce and trace the recurring **Some nearby results did not update…** state to its exact source/pass failure before changing its semantics; replace the large inline warning with a compact accessible warning icon beside **Last refreshed …**, with details and Retry available on demand; and ensure a visible progress bar advances from the real accepted completed/total coverage work whenever Map data is loading.
  - July 30 navigation follow-up: after leaving and returning to Map, the warning disappeared but **Last refreshed …** did not advance. Trace whether the warning was merely cleared during view reconstruction, the failed source actually recovered, or an accepted refresh completed without publishing its timestamp. Tab navigation alone must never fabricate a refresh time; a successfully accepted refresh must update it consistently across tab changes.
  - Preserve **Last refreshed …** while a refresh is in flight, but do not let the timestamp replace or conceal live loading progress. Determinate progress must reflect defensible repository-owned units and reach completion with the accepted result generation; use an accessible indeterminate state only when a total genuinely cannot be known.
  - Before any refresh timestamp exists, use only a compact accessible activity indicator. Do not expose internal stages, completed-unit copy, or invented precision in the routine Map interface.
  - Instrument request identity, context, source, page, cache hit, coalescing, cancellation, and completion without recording precise coordinates or saved addresses.
  - Prove with deterministic tests and request-count measurements that Home-to-Map navigation does not duplicate compatible DC 311 calls, while explicit refreshes and changed search contexts still fetch correctly.
  - Partial data should remain usable, but the interface must name what could not update, what the person can still see, and what Retry will do. Do not expose internal phrases such as **map coverage is incomplete** as the primary user message.
  - July 29 progress: Map uses determinate completed/total coverage passes, partial copy is plain and actionable, and selected-radius coverage continues the live Near You page chain instead of repeating page zero. A deterministic in-flight test now proves Map waits for and reuses the active Near You page before planning missing coverage.
  - July 29 follow-up: one same-build cold/warm pair at every radius completed on normal Wi-Fi with zero failed or timed-out source requests, so the formerly recurring DC 311 warning did not reproduce. Additional constrained/offline, repeated-sample, and physical-iPhone reproduction is optional unless a defect is reported.
  - July 29 follow-up: source-request diagnostics now distinguish the app deadline from transport/decode failure and retain only source, radius bucket, and page offset. DC 311 has an isolated eight-second deadline while the other public sources retain four seconds; deterministic coverage proves the override does not repeat healthy-source work. A same-build live matrix is still required before closing the blocker.
  - August 12 release-prep progress: Map now projects the repository-owned completed/total area contract even when **Last refreshed …** exists, keeps an unresolved warning visible during retry/navigation, advances the timestamp only after an accepted refresh, and presents genuine partial-source state as a compact accessible icon with Retry and explicit dismissal. Deterministic tests cover progress projection plus warning/timestamp recovery. Further device validation is optional.
  - August 12 completion: partial-source details now distinguish an app deadline from another service failure and name the affected source/pass with a direct Retry instruction. Signposts expose privacy-safe cache hit/miss, Near You seed reuse, source/page outcome, cancellation, and completion. Request-count tests prove compatible selected-radius reuse while explicit refresh and changed search contexts still fetch.
- [x] **P0 — Establish a repeatable Map performance baseline.** Five cold/warm pairs at every radius establish the Simulator baseline; the capture CSV now attributes aggregate transport, decoding, mapping, merging, cache encoding, annotation diff, and annotation application time in addition to source totals and milestones.
  - Five-pair iPhone 17 Pro Simulator baselines now cover 0.25, 0.5, and 1 mile for the 30-day context. Launch-to-first-markers improves from a 3.710-second cold median to 2.145 seconds warm at the default radius; bounded coverage remains partial in every run and live DC 311 pagination is still the leading cost. Additional device matrices are optional.
  - July 29 follow-up: the capture CSV now separates timed-out requests and records privacy-safe failed source/offset pairs, so the next normal, constrained, offline-recovery, and physical runs can distinguish an app deadline from public-service failure.
  - August 12 follow-up: a same-build five-pair cold/warm Simulator matrix at 0.25, 0.5, and 1 mile completed after hardening the capture tool against missing early/final milestones. Twenty-eight of thirty runs had no failed source request; two runs each had one isolated DC 311 app-deadline timeout. Warm cache improved first-marker delivery but not bounded reconciliation. Additional device matrices are optional.
- [x] **P1 — Validate the simplified Near You snapshot.** Automated task and accessibility coverage validates the implemented Snapshot-first hierarchy, dynamic status insights, and saved-Home context; optional device observations are non-blocking.
  - Content audit and three-concept state comparison completed July 28. Snapshot-first is implemented with a focused Neighborhood Summary and up to four status-aware insights.
  - July 30 tester follow-up: add a compact visual confirmation beside a saved Home address so the row communicates **Saved as Home** at a glance. Explore a small check/status badge or equivalent treatment that complements the purple Home icon without relying on green or color alone; include an explicit VoiceOver label, Dynamic Type behavior, and clear unsaved/removal-state transitions. Treat this as P1 presentation clarity rather than a release-blocking P0 defect.
  - July 29 progress: automated task paths pass in the full UI suite; a largest-accessibility-text check verifies the search context, all status controls, and Neighborhood Summary reachability on the smallest compatible installed Simulator. Manual VoiceOver and physical-iPhone observations are optional.
  - July 29 follow-up: the focused spoken-description audit and explicit 44-point target checks cover the search context, status controls, and Neighborhood Summary. A broader audit exercise also found and corrected status-text contrast, relative-time clipping, and multiline At Home copy; screen-wide heuristic findings without an identifiable element remain unsuitable as a release gate. Manual VoiceOver order/rotor and physical-iPhone observations are optional.
  - August 12 release-prep follow-up: the complete UI suite again passes the Snapshot task paths, largest accessibility text, focused VoiceOver metadata, Light/Dark Mode, and portrait/landscape launch coverage. Manual VoiceOver order/rotor and physical-iPhone observations are optional.
  - August 12 build-13 progress: the At Home row now shows a compact check-and-**Saved** treatment only after persistence succeeds, uses one concise **Saved as Home** accessibility label, and stacks without truncating the address at accessibility sizes. Store and UI tests cover successful persistence, simulated encoding failure, removal, and largest Dynamic Type.
  - Keep City Services hidden on Near You until supported direct 311 functionality or another approved reporting path is live and nearby Restaurant Health results have a dependable reviewed source.

## 1. Release stability and data correctness — critical

- [x] Trace any missing nearby record through ArcGIS paging, transfer limits, per-source allocation, cache acceptance, filtering, clustering, and final annotations. Source signposts expose privacy-safe radius/offset/deadline outcomes; repository and cache tests cover allocation, transfer continuation, and reconciliation; `MapItemPipeline` gives an in-memory disposition from received record through filter, coordinate eligibility, and final annotation without logging identifiers.
- [x] Define and test the same-center radius inclusion invariant: with equal filters and period, every identifier returned at 0.25 mile must remain available at 0.5 and 1 mile, subject only to explicit source failure. The deterministic test deliberately omits close-in records from wider source responses and proves the independent close-in pass restores the full identifier subset at both wider radii.
- [x] Accept the current independent close-in and selected-radius behavior for release based on deterministic invariant coverage. Optional physical observations may inform follow-up work but do not block version 1.0.
- [x] Add deterministic coverage for delayed and out-of-order summaries, cancellation, cache-hit refresh, rapid context changes, offline recovery, partial sources, and stale-generation rejection.
  - July 29 completion: focused store tests now prove that a slower earlier location cannot replace the latest context, cancellation publishes no late page, transient/out-of-order summaries cannot replace newer state, fresh cache hits avoid duplicate work, stale cache survives offline refresh failure, partial sources reconcile independently, and old schema generations are rejected.
- [x] Validate approximate location, the 25-mile near/far threshold, every side of the District boundary, relaunch recovery, and later transition to a valid in-DC location. Deterministic policy tests cover these boundaries; unreported physical behavior is accepted for version 1.0.
- [x] Accept rapid source, category, status, radius, period, location, and reset behavior based on Simulator context-switch and stale-result rejection coverage. A physical stress pass is optional.
- [x] Repeat the live 311, Building Permit, and DDOT schema audit before each TestFlight release and update fixtures when contracts change.
  - July 29 audit: all three live layers remain queryable point layers and contain every field required by their current adapters. `scripts/audit-live-arcgis-schemas.sh` makes this a reproducible pre-release gate; it must be rerun for every future candidate. No fixture update was required.
- [x] Add privacy-safe diagnostics for refresh and coverage failures without collecting precise location or saved addresses.
  - Refresh, pagination, and coverage failures now emit only source/pass labels, approved radius buckets, pagination limits/offsets, and retained item counts. Tests reject the private coordinate and place-name examples from recorded contexts.

## 2. App Store release readiness — critical

- [x] Complete automated accessibility, Dynamic Type, VoiceOver metadata, Reduce Motion, Light/Dark Mode, and smallest-screen checks. Manual device observations are optional.
  - July 29 progress: iPhone 17e UI checks pass at the largest accessibility text size, the focused accessibility-description audit passes, and all four Light/Dark portrait/landscape launch configurations pass. Copy confirmations now suppress their transition when Reduce Motion is enabled. Manual VoiceOver order/rotor and physical-device observations are optional.
- [ ] Verify production icon, screenshots, privacy report, public URLs, About content, attribution, and the independent-app disclosure in the selected release build.
  - July 30 progress: the 1024-pixel icon and both four-image screenshot sets have exact dimensions and no alpha; the source and archived privacy manifests validate; public marketing, privacy, and support routes respond; and About plus the website retain attribution and independent-app disclosures. `scripts/audit-release-assets.sh` reproduces these checks. Build 10 was archived and uploaded successfully; physical-device observations are optional.
  - August 12 build-13 progress: the asset/public-URL audit and all three live ArcGIS contract audits pass. Xcode archive/store validation succeeds, and `scripts/audit-release-archive.sh` confirms version/build, bundle metadata, usage descriptions, device family, encryption declaration, privacy manifest, and entitlements before local signature verification stops on `CSSMERR_TP_NOT_TRUSTED`. The machine currently reports no valid code-signing identity, so signing trust and exported-product privacy-report review remain distribution checkpoints; no signing configuration was changed.
  - August 12 follow-up: About now exposes the installed version/build plus offline privacy, direct-ArcGIS, photo-processing, attribution, and independent-app disclosures. Places adds a confirmed Remove Home action that also disables Home auto-watch and new-near-Home alerts without deleting existing watches. Automated listing checks enforce metadata limits, required statements, secure URLs, and absence of placeholders; screenshot checks now enforce exact ordering, PNG/RGB encoding, dimensions, and no alpha.
- [x] External beta and physical-device passes are optional for version 1.0. Builds 10, 11, and 12 completed App Store Connect processing on July 30; reported defects remain actionable, but tester-group assignment and an external soak do not block public App Review.
- [x] Use [App Store readiness](app-store-readiness.md) as the operational gate and [App Store listing](app-store-listing.md) as copy-ready metadata.

## 3. Direct 311 submission discovery — high, contract-gated

This remains the highest-priority product-development track after TestFlight stabilization. Do not implement direct submission until discovery identifies a supported, permissioned, production-appropriate mechanism.

- [x] Finish locally testable camera-unavailable, denied/restricted camera, cancellation, picker-error, and reselection behavior without losing the draft. Permission and photo-analysis races have deterministic coverage; further limited-library and physical Camera/Photos observations are optional.
- [x] Accept Camera and Photos behavior for version 1.0 based on local coverage and the owner's unreported-behavior policy. The previously reported unreliable DC 311 website remains handled by preferring the official app and retaining an explicit website fallback.
- [x] Identify the currently documented DC 311 routes and assess the legacy Open311 endpoint, partner/deep-link evidence, and unsafe private alternatives.
  - July 29 completion: current OUC sources confirm the official app, portal, phone, X, and Text DC311 channels. Read-only checks found the legacy Open311 endpoint unreachable and no current key, test, terms, or support contract. DC Pulse now offers user-controlled `NEW` and `STATUS` text handoffs without sending or pre-filling a message. See [Direct DC 311 submission discovery](direct-311-submission-discovery.md).
- [x] Document the direct-submission contract questions and a safe non-production verification approach.
  - Authentication, fields, service definitions, photo handling, contact/privacy rules, rate limits, idempotency, cancellation, confirmation behavior, terms, and an approval-gated test plan are recorded in the discovery document. Direct submission remains blocked pending a supported District contract.
- Do not automate the public portal, depend on private Salesforce interfaces, or send live test requests without deliberate approval.
- If a supported route exists, design an injected client with idempotency, cancellation, validation, retry boundaries, and a returned DC confirmation number while preserving official handoff fallback.
- Keep every inferred photo/category/location value editable and never represent a draft as submitted without DC confirmation.

## 4. Nearby restaurant inspection ingestion — high, data-gated

- Ship nearby inspection results only after verifying a stable supported source or approving a separately reviewed ingestion service.
  - July 29 follow-up: current DC Health guidance still points to the HTML inspection database and confirms pass/fail reporting plus a 24-hour-to-seven-day publication review window; no supported machine interface was found. Live exposure remains blocked.
- Center the future map on the active search location and default to closures, follow-up-required inspections, and Priority/Priority Foundation violations, with an explicit all-reports filter.
  - July 29 completion: the transport-independent query boundary now enforces the active center, finite positive radius, attention/all filter semantics, and newest-first ordering with deterministic tests.
- Include establishment, inspection date, outcome, notable violations, freshness, and authoritative attribution in every result.
  - July 29 completion: the normalized inspection model and version 1 fixture retain every required field plus coordinates, feed generation date, source URL, and report URL.
- If scraping is the only route, require a legal, reliability, caching, rate-limit, maintenance, and operating-cost review; run it as monitored server-side ingestion rather than on-device scraping.
- Add versioned payloads, source-change detection, fixture/schema tests, stale-data warnings, health monitoring, and a kill switch before exposure.
  - July 29 progress: a versioned adapter now fails closed for disabled, malformed, unsupported-version, changed-schema, stale/future, unattributed, insecure, out-of-DC, and invalid-count feeds. The errors provide future stale/health state inputs; production monitoring and a remotely operable switch remain dependent on an approved transport.
- Until useful nearby data exists, do not present generic links as location-specific reports.

## 5. Opportunistic background notifications — high, capability-gated

- [x] Add an injectable background-refresh scheduling boundary and a system `BGTaskScheduler` adapter without activating protected capabilities.
- [x] Add deterministic registration and rescheduling orchestration that schedules only after registration succeeds.
- [x] Cancel expired work and complete the system task exactly once even when cancellation races normal completion.
- [x] Report task success only when refresh work explicitly succeeds; thrown, failed, cancelled, and expired work reports failure.
- [x] Persist consecutive failures and apply bounded exponential retry/backoff, resetting to the normal interval after success.
- [x] Coalesce launch, foreground, manual, and future background refresh triggers through one persisted refresh gate to prevent duplicate checks and alerts.
- [x] Add source-specific identifier refresh and bounded batching for 311, Building Permits, and DDOT permits.
- [x] Refresh Home auto-watch with an eight-day, distance-scoped, page- and item-bounded plan; deduplicate returned records and existing event keys.
- [x] Preserve the distinction between normalized lifecycle changes and silent age-derived New-to-Active presentation changes through one shared event policy used by watch refresh, persistence, and observations.
- [x] Add recovery UI when notifications or Background App Refresh are disabled or restricted; foreground/manual checks remain available.
- Test allowed, denied, offline, low-power, expired, and terminated-app behavior on physical iPhones.
- Obtain explicit approval before adding the permitted task identifier, wiring live registration, or enabling Background Modes/background fetch. Defer server polling and APNs until product use demonstrates the need.

## 6. Item-detail depth and civic actions — medium

- Validate DC 311 request-ID search, paste behavior, cancellation, and official-site failure on a physical iPhone.
- Investigate only supported or permissioned record-detail links; do not guess URLs, scrape authenticated pages, or persist private Salesforce identifiers.
- Improve official permit-violation handoffs only when DOB or DDOT publishes supported address- or permit-specific parameters.
- [x] Add focused tests for source-specific summaries, missing fields, stable formatting, and exclusion of hidden coordinates or irrelevant attributes.
  - July 29 completion: focused item-detail tests now cover DC 311 and DDOT source-specific identifiers/date labels, whitespace-only optional fields, curated attributes, stable field order, and exclusion of address, narrative, and coordinate context from Copy All Details.

## 7. Additional civic datasets — medium

- Add datasets only with source-specific adapters, fixtures, partial-failure behavior, filters, attribution, accessibility, freshness, and a documented user need.

## 8. Later product expansion — deferred

- Reassess Siri/App Intents civic queries only after iOS 27 and its public SDK behavior are stable; preserve scope, freshness, location privacy, and filtered-app handoff.
- Add a Settings-controlled Flock camera overlay only after a licensed, attributable, freshness-aware location source is verified; do not relabel generic camera layers.
- Consider widgets for Home and followed places, longer-term trend dashboards/export, and additional notification geographies after the first background-refresh model is proven.
- Consider privacy-conscious server polling and APNs only if opportunistic refresh is insufficient for demonstrated user needs.
