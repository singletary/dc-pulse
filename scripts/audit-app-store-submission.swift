#!/usr/bin/env xcrun swift

import Foundation

enum AuditError: Error, CustomStringConvertible {
    case failed(String)

    var description: String {
        switch self {
        case .failed(let message): "App Store submission audit failed: \(message)"
        }
    }
}

struct Submission: Decodable {
    struct Candidate: Decodable {
        let appName: String
        let bundleIdentifier: String
        let marketingVersion: String
        let buildNumber: Int
        let highestUploadedBuild: Int
    }

    struct AgeRating: Decodable {
        let expectedGlobalRating: String
        let madeForKids: Bool
        let overrideToHigherRating: Bool
        let inAppControls: [String: Bool]
        let capabilities: [String: Bool]
        let contentFrequency: [String: String]
        let chanceBasedActivities: [String: Bool]
    }

    struct AppPrivacy: Decodable {
        struct DataType: Decodable {
            let type: String
            let linkedToIdentity: Bool
            let usedForTracking: Bool
            let purposes: [String]
            let recipient: String
        }

        let tracking: Bool
        let developerAdvertising: Bool
        let thirdPartyAdvertising: Bool
        let developerAnalytics: Bool
        let developerDiagnostics: Bool
        let dataLinkedToIdentity: Bool
        let privacyPolicyURL: String
        let privacyChoicesURLRequired: Bool
        let conservativeDataTypes: [DataType]
    }

    struct ExportCompliance: Decodable {
        let usesNonExemptEncryption: Bool
        let implementsProprietaryOrNonStandardCryptography: Bool
        let usesOnlyAppleOperatingSystemHTTPS: Bool
        let documentationUploadExpected: Bool
        let accountOwnerLegalConfirmationRequired: Bool
    }

    struct ReviewAndRelease: Decodable {
        let signInRequired: Bool
        let demoAccountRequired: Bool
        let reviewContactStatus: String
        let releaseMethod: String
        let phasedRelease: Bool
        let primaryCategory: String
        let secondaryCategory: String
        let primaryLanguage: String
        let initialTerritories: [String]
        let contentRightsUsesThirdPartyContent: Bool
    }

    let schemaVersion: Int
    let candidate: Candidate
    let ageRating: AgeRating
    let appPrivacy: AppPrivacy
    let exportCompliance: ExportCompliance
    let reviewAndRelease: ReviewAndRelease
}

let repositoryRoot = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let packetURL = repositoryRoot.appendingPathComponent("release/app-store-connect/submission.json")
let projectURL = repositoryRoot.appendingPathComponent("DCPulse/DCPulse.xcodeproj/project.pbxproj")
let privacyManifestURL = repositoryRoot.appendingPathComponent("DCPulse/DCPulse/PrivacyInfo.xcprivacy")
let listingURL = repositoryRoot.appendingPathComponent("docs/app-store-listing.md")

func fail(_ message: String) throws -> Never {
    throw AuditError.failed(message)
}

func require(_ condition: @autoclosure () -> Bool, _ message: String) throws {
    guard condition() else { try fail(message) }
}

func occurrences(of needle: String, in haystack: String) -> Int {
    haystack.components(separatedBy: needle).count - 1
}

let packetData = try Data(contentsOf: packetURL)
let submission = try JSONDecoder().decode(Submission.self, from: packetData)
let project = try String(contentsOf: projectURL, encoding: .utf8)
let listing = try String(contentsOf: listingURL, encoding: .utf8)
let privacyData = try Data(contentsOf: privacyManifestURL)
let privacyObject = try PropertyListSerialization.propertyList(from: privacyData, format: nil)
guard let privacyManifest = privacyObject as? [String: Any] else {
    try fail("privacy manifest is not a dictionary")
}

try require(submission.schemaVersion == 1, "unsupported packet schema")
try require(submission.candidate.appName == "DC Pulse", "unexpected app name")
try require(submission.candidate.bundleIdentifier == "com.dcpulseapp.DCPulse", "unexpected bundle identifier")
try require(submission.candidate.marketingVersion == "1.0", "unexpected marketing version")
try require(submission.candidate.buildNumber > submission.candidate.highestUploadedBuild, "candidate build must exceed every uploaded build")

for (expected, minimumOccurrences) in [
    ("CURRENT_PROJECT_VERSION = \(submission.candidate.buildNumber);", 2),
    ("MARKETING_VERSION = \(submission.candidate.marketingVersion);", 2),
    ("PRODUCT_BUNDLE_IDENTIFIER = \(submission.candidate.bundleIdentifier);", 2),
    ("INFOPLIST_KEY_CFBundleDisplayName = \"\(submission.candidate.appName)\";", 2),
    ("INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO;", 2)
] {
    try require(occurrences(of: expected, in: project) >= minimumOccurrences, "app Debug/Release settings do not both contain: \(expected)")
}

try require(submission.ageRating.expectedGlobalRating == "4+", "expected rating must remain 4+")
try require(!submission.ageRating.madeForKids, "Made for Kids must remain off")
try require(!submission.ageRating.overrideToHigherRating, "age-rating override must remain off")
try require(submission.ageRating.inAppControls.values.allSatisfy { !$0 }, "in-app age controls must all be No")
try require(submission.ageRating.capabilities["socialMedia"] == false, "July 2026 social-media question must be answered No")
try require(submission.ageRating.capabilities.values.allSatisfy { !$0 }, "age-rating capabilities must all be No")
try require(submission.ageRating.contentFrequency.count == 14, "all 14 content-frequency answers are required")
try require(submission.ageRating.contentFrequency.values.allSatisfy { $0 == "none" }, "content-frequency answers must all be none")
try require(submission.ageRating.chanceBasedActivities.values.allSatisfy { !$0 }, "chance-based activities must all be No")

try require(!submission.appPrivacy.tracking, "tracking must be No")
try require(!submission.appPrivacy.developerAdvertising && !submission.appPrivacy.thirdPartyAdvertising, "advertising must be No")
try require(!submission.appPrivacy.developerAnalytics && !submission.appPrivacy.developerDiagnostics, "developer analytics and diagnostics must be No")
try require(!submission.appPrivacy.dataLinkedToIdentity, "data linked to identity must be No")
try require(!submission.appPrivacy.privacyChoicesURLRequired, "privacy choices URL should remain optional")
guard let privacyPolicyURL = URL(string: submission.appPrivacy.privacyPolicyURL) else {
    try fail("privacy policy URL is invalid")
}
try require(privacyPolicyURL.scheme == "https" && privacyPolicyURL.host == "dcpulseapp.com", "privacy policy must use secure first-party URL")
try require(submission.appPrivacy.conservativeDataTypes.count == 1, "conservative privacy disclosure must contain one data type")
let location = submission.appPrivacy.conservativeDataTypes[0]
try require(location.type == "Precise Location", "conservative data type must be Precise Location")
try require(!location.linkedToIdentity && !location.usedForTracking, "Precise Location must not be linked or tracked")
try require(location.purposes == ["App Functionality"], "Precise Location purpose must be App Functionality")
try require(location.recipient == "DC government ArcGIS services", "Precise Location recipient changed")

try require(!submission.exportCompliance.usesNonExemptEncryption, "non-exempt encryption must remain No")
try require(!submission.exportCompliance.implementsProprietaryOrNonStandardCryptography, "custom cryptography must remain No")
try require(submission.exportCompliance.usesOnlyAppleOperatingSystemHTTPS, "Apple operating-system HTTPS declaration is required")
try require(!submission.exportCompliance.documentationUploadExpected, "unexpected export documentation requirement")
try require(submission.exportCompliance.accountOwnerLegalConfirmationRequired, "account-owner legal confirmation must remain required")

try require(!submission.reviewAndRelease.signInRequired && !submission.reviewAndRelease.demoAccountRequired, "review must not require an account")
try require(submission.reviewAndRelease.reviewContactStatus == "owner-entry-required", "private review contact must remain an owner-entered field")
try require(submission.reviewAndRelease.releaseMethod == "manual", "initial release method must be manual")
try require(!submission.reviewAndRelease.phasedRelease, "initial phased release must remain off")
try require(submission.reviewAndRelease.primaryCategory == "Reference", "unexpected primary category")
try require(submission.reviewAndRelease.secondaryCategory == "Navigation", "unexpected secondary category")
try require(submission.reviewAndRelease.primaryLanguage == "en-US", "unexpected primary language")
try require(submission.reviewAndRelease.initialTerritories == ["US"], "initial territory must be US")
try require(submission.reviewAndRelease.contentRightsUsesThirdPartyContent, "public-record content rights answer must be Yes")

try require(privacyManifest["NSPrivacyTracking"] as? Bool == false, "privacy manifest tracking must be false")
try require((privacyManifest["NSPrivacyCollectedDataTypes"] as? [Any])?.isEmpty == true, "privacy manifest must declare no developer-collected data")
try require(listing.contains("Manually release this version"), "listing is missing manual-release instruction")
try require(listing.contains("Precise Location"), "listing is missing conservative location disclosure")
try require(listing.contains("Sign-in required:** No"), "listing is missing no-sign-in review answer")
try require(listing.contains("expected Apple global rating **4+**"), "listing is missing the expected 4+ age rating")
try require(listing.contains("social media"), "listing is missing the current social-media capability answer")

let rawPacket = String(decoding: packetData, as: UTF8.self)
for forbidden in ["reviewContactEmail", "reviewContactPhone", "reviewContactName", "TODO", "TBD", "example.com"] {
    try require(!rawPacket.localizedCaseInsensitiveContains(forbidden), "private or placeholder field is present: \(forbidden)")
}

print("App Store submission audit passed for DC Pulse \(submission.candidate.marketingVersion) (\(submission.candidate.buildNumber)).")
print("Prepared: candidate selection, age rating, App Privacy, export compliance, and manual review/release configuration.")
