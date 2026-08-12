#!/usr/bin/env xcrun swift

import Foundation

enum AuditError: Error, CustomStringConvertible {
    case failed(String)

    var description: String {
        switch self {
        case .failed(let message): "App Store listing audit failed: \(message)"
        }
    }
}

let repositoryRoot = URL(fileURLWithPath: #filePath)
    .deletingLastPathComponent()
    .deletingLastPathComponent()
let listingURL = repositoryRoot.appendingPathComponent("docs/app-store-listing.md")
let listing = try String(contentsOf: listingURL, encoding: .utf8)

func fail(_ message: String) throws -> Never {
    throw AuditError.failed(message)
}

func quotedField(_ name: String) throws -> String {
    let escapedName = NSRegularExpression.escapedPattern(for: name)
    let pattern = #"\*\*\#(escapedName)\*\*[^\n]*\n\n> ([^\n]+)"#
    let expression = try NSRegularExpression(pattern: pattern)
    let range = NSRange(listing.startIndex..., in: listing)
    guard let match = expression.firstMatch(in: listing, range: range),
          let valueRange = Range(match.range(at: 1), in: listing) else {
        try fail("missing \(name)")
    }
    return String(listing[valueRange]).trimmingCharacters(in: .whitespacesAndNewlines)
}

func section(between start: String, and end: String) throws -> String {
    guard let startRange = listing.range(of: start),
          let endRange = listing.range(of: end, range: startRange.upperBound..<listing.endIndex) else {
        try fail("missing section between \(start) and \(end)")
    }
    return String(listing[startRange.upperBound..<endRange.lowerBound])
}

func blockquoteText(_ markdown: String) -> String {
    markdown.split(separator: "\n", omittingEmptySubsequences: false)
        .map { line in
            line.hasPrefix("> ") ? String(line.dropFirst(2)) : String(line)
        }
        .joined(separator: "\n")
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

func requireLimit(_ value: String, field: String, maximum: Int) throws {
    guard value.count <= maximum else {
        try fail("\(field) has \(value.count) characters; maximum is \(maximum)")
    }
}

let name = try quotedField("Name")
let subtitle = try quotedField("Subtitle")
let promotionalText = try quotedField("Promotional text")
let keywords = try quotedField("Keywords")
let supportURL = try quotedField("Support URL")
let marketingURL = try quotedField("Marketing URL")
let privacyURL = try quotedField("Privacy Policy URL")
let description = blockquoteText(try section(between: "**Description**", and: "**Keywords**"))
let reviewNotes = blockquoteText(try section(between: "**Review notes**", and: "App Review contact"))

try requireLimit(name, field: "Name", maximum: 30)
try requireLimit(subtitle, field: "Subtitle", maximum: 30)
try requireLimit(promotionalText, field: "Promotional text", maximum: 170)
try requireLimit(description, field: "Description", maximum: 4_000)
try requireLimit(reviewNotes, field: "Review notes", maximum: 4_000)
guard keywords.utf8.count <= 100 else {
    try fail("Keywords use \(keywords.utf8.count) UTF-8 bytes; maximum is 100")
}

for (label, value) in [
    ("Support URL", supportURL),
    ("Marketing URL", marketingURL),
    ("Privacy Policy URL", privacyURL)
] {
    guard let url = URL(string: value), url.scheme == "https", url.host == "dcpulseapp.com" else {
        try fail("\(label) must be a secure dcpulseapp.com URL")
    }
}

let requiredStatements = [
    "independent application",
    "Location permission is optional",
    "No account",
    "does not upload the selected photo",
    "Manually release this version",
    "Precise Location"
]
for statement in requiredStatements where !listing.localizedCaseInsensitiveContains(statement) {
    try fail("required statement is missing: \(statement)")
}

for placeholder in ["TODO", "TBD", "example.com", "lorem ipsum"]
where listing.localizedCaseInsensitiveContains(placeholder) {
    try fail("placeholder text remains: \(placeholder)")
}

print("App Store listing audit passed.")
print("Name \(name.count)/30; subtitle \(subtitle.count)/30; promotional text \(promotionalText.count)/170; keywords \(keywords.utf8.count)/100 bytes; description \(description.count)/4000; review notes \(reviewNotes.count)/4000.")
