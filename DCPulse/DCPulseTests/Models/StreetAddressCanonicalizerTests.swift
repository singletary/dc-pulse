import Testing
@testable import DCPulse

struct StreetAddressCanonicalizerTests {
    @Test func matchesOfficialAndSavedAddressAbbreviations() {
        #expect(StreetAddressCanonicalizer.matches(
            "9999 Example Ave. NW, Washington, DC 20001",
            "9999 EXAMPLE AVENUE NORTHWEST"
        ))
        #expect(StreetAddressCanonicalizer.matches(
            "1200 Sample Boulevard Northeast",
            "1200 Sample Blvd NE"
        ))
    }

    @Test func ignoresHarmlessFormattingAndLocalityDifferences() {
        #expect(StreetAddressCanonicalizer.matches(
            "42 Test Road, Washington, District of Columbia",
            " 42 test rd. "
        ))
    }

    @Test func doesNotMatchNeighboringOrDifferentStreets() {
        #expect(!StreetAddressCanonicalizer.matches(
            "9999 Example Avenue NW",
            "9998 Example Avenue NW"
        ))
        #expect(!StreetAddressCanonicalizer.matches(
            "9999 Example Avenue NW",
            "9999 Example Place NW"
        ))
        #expect(!StreetAddressCanonicalizer.matches(
            "100 N Street NW",
            "100 North Street Northwest"
        ))
        #expect(!StreetAddressCanonicalizer.matches("", ""))
    }
}
