import Foundation

nonisolated enum StreetAddressCanonicalizer {
    static func matches(_ first: String, _ second: String) -> Bool {
        let firstComponents = components(for: first)
        return !firstComponents.isEmpty && firstComponents == components(for: second)
    }

    static func components(for address: String) -> [String] {
        var components = address.lowercased()
            .split { !$0.isLetter && !$0.isNumber }
            .map(String.init)

        while let last = components.last, localityComponents.contains(last) || isZIPCode(last) {
            components.removeLast()
        }

        components = components.map { streetTypeAliases[$0] ?? $0 }
        if let last = components.indices.last,
           let direction = directionalSuffixAliases[components[last]] {
            components[last] = direction
        }
        return components
    }

    private static let streetTypeAliases: [String: String] = [
        "av": "avenue", "ave": "avenue",
        "blvd": "boulevard",
        "cir": "circle",
        "ct": "court",
        "dr": "drive",
        "hwy": "highway",
        "ln": "lane",
        "pkwy": "parkway",
        "pl": "place",
        "rd": "road",
        "sq": "square",
        "st": "street", "ter": "terrace", "trl": "trail"
    ]

    private static let directionalSuffixAliases: [String: String] = [
        "n": "north", "ne": "northeast", "nw": "northwest",
        "s": "south", "se": "southeast", "sw": "southwest",
        "e": "east", "w": "west"
    ]

    private static let localityComponents: Set<String> = [
        "washington", "dc", "district", "of", "columbia"
    ]

    private static func isZIPCode(_ component: String) -> Bool {
        (component.count == 5 || component.count == 9) && component.allSatisfy(\.isNumber)
    }
}
