# App Store Connect submission packet

Last verified against Apple's published App Store Connect guidance: August 12, 2026.

This is the canonical entry packet for the first public release. The machine-readable source is [`release/app-store-connect/submission.json`](../release/app-store-connect/submission.json), and `scripts/audit-app-store-submission.swift` checks it against the Xcode project, privacy manifest, and listing copy. It prepares answers but does not sign, upload, select a build, change App Store Connect, provide legal advice, or store private review-contact details.

## 1. Candidate selection

- App: **DC Pulse**
- Bundle identifier: `com.dcpulseapp.DCPulse`
- Version: **1.0**
- Replacement candidate: **build 13**
- Highest confirmed App Store Connect upload: **build 12**
- Selection rule: build 13 is valid because App Store Connect build numbers must advance beyond uploaded build 12.
- App Store Connect action: select the processed build matching version 1.0 and build 13 after a successful signed upload. Do not select an archive by filename alone.

## 2. Age rating

Expected Apple global rating: **4+**. Use **Not Applicable** for Made for Kids and for an override to a higher rating.

Answer **No** for parental controls, age assurance, unrestricted web access, user-generated content, messaging/chat, advertising, social media, social media disabled for users under 13, gambling, and loot boxes. Answer **None** for every content-frequency descriptor: profanity/crude humor; horror/fear; alcohol, tobacco, or drugs; health/wellness; medical/treatment information; mature/suggestive themes; sexual content/nudity; graphic sexual content/nudity; cartoon/fantasy violence; realistic violence; prolonged graphic/sadistic violence; guns/weapons; simulated gambling; and contests.

DC Pulse opens specific official destinations through system URL handling; it does not provide an embedded unrestricted browser. Public civic records are publisher-authored read-only data, not user-generated content or a social feed within DC Pulse. Apple's July 2026 social-media capability question is therefore **No**.

Apple calculates global and regional ratings from the questionnaire. Confirm the resulting panels before submission rather than overriding the calculated rating.

## 3. App Privacy

- Tracking: **No**
- Data linked to identity: **No**
- Developer or third-party advertising: **No**
- Developer analytics or diagnostics collection: **No**
- Privacy policy: `https://dcpulseapp.com/#privacy`
- Privacy Choices URL: not required; Home and remaining local data can be removed in the app or by deleting the app.

Use the existing conservative product-page disclosure for **Precise Location**: not linked to identity, not used for tracking, and used only for **App Functionality**. A selected search coordinate is transmitted directly to DC government ArcGIS services to service the nearby-record request. DC Pulse has no intermediary server and attaches no account or device identifier.

Photos, Home, followed places, watches, preferences, cached records, and the notification inbox remain on-device. DC Pulse does not upload a selected photo. Reconfirm these answers if networking, analytics, advertising, diagnostics, authentication, storage, or third-party SDK behavior changes.

## 4. Export compliance

The app uses Apple-provided `URLSession` HTTPS and does not implement proprietary or non-standard cryptography. `ITSAppUsesNonExemptEncryption` is `NO` in both app build configurations. The expected App Store Connect outcome is that no encryption-document upload is required.

The account owner must still answer Apple's export-compliance flow truthfully and remains responsible for the legal determination. If the implementation gains custom cryptography or a non-exempt dependency, stop and reassess before uploading.

## 5. Review and release configuration

- Sign-in required: **No**
- Demo account required: **No**
- Primary category: **Reference**
- Secondary category: **Navigation**
- Primary language: **English (U.S.)**
- Initial territory: **United States**
- Content rights: **Yes**, the app displays attributed third-party public records.
- Release option: **Manually release this version**
- Phased release: **Off** for the initial release

Enter the App Review contact name, monitored private email, and reachable telephone number directly in App Store Connect. Never add those private values to this repository. Paste the review notes from [`app-store-listing.md`](app-store-listing.md), confirm the selected build, and save the manual-release option before submitting.

After approval, the version should enter **Pending Developer Release**. The account owner can then choose **Release This Version** when ready; do not automate that irreversible public-release action from this repository.

## Official Apple references

- [Set an app age rating](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/)
- [Age rating values and definitions](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions)
- [Manage app privacy](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy)
- [Complying with encryption export regulations](https://developer.apple.com/documentation/security/complying-with-encryption-export-regulations)
- [Select an App Store version release option](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/select-an-app-store-version-release-option)
