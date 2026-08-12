# App Store listing — version 1.0

This document is the canonical copy-ready metadata package for the first public DC Pulse App Store listing: product-page text, classification, privacy answers, review notes, and screenshot order. Operational release gates live in [App Store readiness](app-store-readiness.md), and build availability lives in [release status](release-status.md). Character limits were checked against Apple's July 2026 App Store Connect reference. Copy should be pasted as plain text.

## Product page

**Name** — 8 of 30 characters

> DC Pulse

**Subtitle** — 29 of 30 characters

> DC requests, permits & places

**Promotional text** — 150 characters

> Explore nearby 311 requests and public permits, follow places that matter, watch status changes, and understand what’s changing across Washington, DC.

**Description**

> See what’s changing around you in Washington, DC.
>
> DC Pulse brings nearby 311 service requests, building permits, and DDOT construction permits into one approachable, map-forward iPhone app. Start with what’s happening near you, explore another address or ward, and open any record for clear source-specific details.
>
> EXPLORE NEARBY
>
> • See new, active, and recently resolved 311 requests
> • Discover building and public-space construction permits
> • Browse a chronological list or explore an interactive clustered map
> • Choose a quarter-mile, half-mile, or one-mile search radius
> • Compare the last 30 days with broader time ranges
>
> FOLLOW WHAT MATTERS
>
> • Save Home and follow other DC locations
> • Watch individual requests and permits
> • Review status changes in an on-device notification inbox
> • Automatically watch newly discovered items close to Home
> • See nearby 311 trends and noteworthy changes
>
> TAKE THE NEXT STEP
>
> • Start a 311 draft with a photo and an editable on-device category suggestion
> • Continue to the official DC 311 portal to review and submit
> • Open official reporting destinations for possible permit violations
>
> BUILT WITH PRIVACY IN MIND
>
> DC Pulse has no account system, advertising, or developer analytics. Saved places, watches, preferences, cached results, and the notification inbox remain on your device. You can remove the saved Home address from Places, and deleting the app removes the remaining local data. Photo suggestions are generated on-device. Location access is optional—you can browse by ward or search around a DC address instead.
>
> DC Pulse is an independent application and is not an official application of the Government of the District of Columbia. Public-record availability, accuracy, categorization, geocoding, and update timing depend on the source agencies. DC Pulse does not create, manage, resolve, approve, or verify government requests or permits.

**Keywords** — 88 of 100 bytes

> 311,civic,permits,construction,neighborhood,map,open data,service requests,DDOT,district

**Support URL**

> https://dcpulseapp.com/#support

Keep the monitored private contact form available through beta testing and App Review.

**Marketing URL**

> https://dcpulseapp.com

**Privacy Policy URL**

> https://dcpulseapp.com/#privacy

**Copyright**

> 2026 Michael Singletary

App Store Connect adds the copyright symbol automatically.

## Classification and availability recommendations

- Primary category: **Reference**
- Secondary category: **Navigation**
- Primary language: **English (U.S.)**
- Initial availability: **United States**
- License agreement: Apple's standard EULA
- Release option: **Manually release this version** for the first public launch
- Content rights: **Yes, the app accesses third-party public records.** DC government/DC Open Data attribution is included, and the app links to authoritative sources.
- Age rating: expected Apple global rating **4+**, subject to completing Apple's current questionnaire truthfully and confirming the calculated regional panels. DC Pulse has no parental controls or age assurance and does not provide unrestricted web access, user-generated content, messaging/chat, advertising, social media, gambling, loot boxes, contests, or objectionable content. Choose **Not Applicable** for Made for Kids and for an override to a higher rating.

## App Privacy recommendation

- Tracking: **No**
- Data linked to the user: **No**
- Advertising or third-party advertising: **No**
- Developer analytics: **No**
- Diagnostics collected by the developer: **No**
- Photos or videos collected by DC Pulse: **No**; 311 draft analysis is on-device and the app does not upload the selected photo.
- Contact information collected by the iOS app: **No**; support-form collection occurs on the separate website and is described in the web privacy policy.

Developer-run Map performance checks use Apple signposts visible only during local Instruments profiling. DC Pulse does not upload or persist those signposts, and their metadata excludes coordinates, addresses, saved-place names, record identifiers, query URLs, and device/account identifiers. They therefore do not change the analytics or diagnostics answers above.

Use the conservative disclosure below unless the DC ArcGIS publisher confirms that the coordinate is discarded immediately after servicing each request:

- **Precise Location** — collected, not linked to identity, not used for tracking, used only for **App Functionality**. The selected search coordinate is transmitted directly to DC government ArcGIS services to return nearby records. DC Pulse does not operate an intermediary server or attach an account/device identifier.

This product-page disclosure is separate from `PrivacyInfo.xcprivacy`, which correctly declares that the app developer does not collect data and that on-device preferences use the approved UserDefaults required-reason API.

## App Review information

**Sign-in required:** No.

**Review notes**

> DC Pulse is an independent viewer for public Washington, DC records. No account, subscription, purchase, or demo credentials are required.
>
> Location permission is optional. To exercise the main experience, allow location while using the app, or choose Browse by Ward / Search Around a DC Address from Near You or Places. The app accepts only coordinates inside the Washington, DC service area.
>
> Map and Requests combine three public sources: DC 311 City Service Requests, 2026 Building Permits, and 2026 DDOT Construction Permits. Public services may respond at different speeds; a source-specific warning is shown if one source is temporarily unavailable.
>
> Watch alerts are evaluated when the app refreshes public data, including launch, manual refresh, and throttled foreground refresh. They are not represented as immediate server push notifications or guaranteed background delivery. The notification inbox is stored on-device, and new-near-Home alerts use a fixed 0.1-mile boundary.
>
> Report an Issue to 311 creates an editable draft and performs photo classification on-device. DC Pulse does not read photo GPS metadata, upload the photo, or claim submission. Continue in DC 311 copies the reviewed text and opens the official portal, where the user completes any official transaction.
>
> Restaurant Health is data-gated. The current generic DC Health destinations are not represented as nearby inspection integration. Before advertising this feature, DC Pulse must either provide a useful location-centered map backed by an approved source or remove the placeholder destinations from the public release.
>
> DC Pulse is not affiliated with or endorsed by the Government of the District of Columbia. Source attribution and limitations are visible in the app and at https://dcpulseapp.com/#data.
>
> The About screen shows the installed version/build, an offline privacy summary, public-data attribution, the independent-app disclosure, and links to support and the full privacy policy.

App Review contact first/last name, telephone number, and account email must be entered privately by the account holder. Use a monitored private address and reachable phone number for Apple's review contact fields; do not commit them to the repository.

## Screenshot sequence

All launch screenshots use real application UI staged around a well-known public landmark in **Downtown DC**. Any visible addresses are public records in that demonstration area. They contain no coordinate, saved Home, email, or location associated with the developer or tester. Matching sets are generated for App Store Connect's 6.9-inch (1320 × 2868) and 6.5-inch (1284 × 2778) portrait slots.

1. **Your neighborhood, at a glance.** — Near You overview, status totals, categories, and trends
2. **See what’s changing around you.** — clustered map, search radius, and mixed public sources
3. **Requests and permits, together.** — chronological Requests view
4. **Follow the places that matter.** — Home, wards, address search, and followed places

The colorful light-mode compositions present each unmodified capture within Apple’s native
iPhone 17 Pro continuous display geometry, generated from an iOS Simulator alpha
mask. Their restrained device presentation uses proportions measured from the
Simulator’s iPhone 17 Pro window, with large storefront-readable headlines.

## Submission handoff

- Complete [App Store readiness](app-store-readiness.md) and the current gates in [release status](release-status.md) before submission.
- Keep restaurant inspection language data-gated until useful nearby results are backed by an approved source.
- Confirm the monitored support form, complete the age-rating and App Privacy questionnaires, enter private review contact details, finish export compliance, select the internally verified release build, and choose manual release.
- Submit only after the non-device release gates in [Release status](release-status.md) are complete. External TestFlight and physical-device passes are optional; a specifically reported defect must still be triaged.
