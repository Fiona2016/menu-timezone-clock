import Foundation

public enum TimeZoneSelectionError: Error, Equatable {
    case invalidIdentifier(String)
}

public struct TimeZoneSelection: Equatable {
    public let identifier: String
    public let displayName: String

    public init(identifier: String, displayName: String? = nil) throws {
        guard TimeZone(identifier: identifier) != nil else {
            throw TimeZoneSelectionError.invalidIdentifier(identifier)
        }

        self.identifier = identifier
        self.displayName = displayName ?? Self.defaultDisplayName(for: identifier)
    }

    private static func defaultDisplayName(for identifier: String) -> String {
        let commonNames = [
            "Asia/Shanghai": "Beijing",
            "America/Los_Angeles": "Los Angeles",
            "America/New_York": "New York",
            "Europe/London": "London",
            "Asia/Tokyo": "Tokyo",
            "UTC": "UTC"
        ]

        if let commonName = commonNames[identifier] {
            return commonName
        }

        return identifier
            .split(separator: "/")
            .last
            .map { $0.replacingOccurrences(of: "_", with: " ") }
            ?? identifier
    }
}

public struct TimeZoneClockFormatter {
    private let locale: Locale

    public init(locale: Locale = .current) {
        self.locale = locale
    }

    public func menuBarTitle(
        for selection: TimeZoneSelection,
        at date: Date,
        showsSeconds: Bool
    ) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = TimeZone(identifier: selection.identifier)
        formatter.dateFormat = showsSeconds ? "HH:mm:ss" : "HH:mm"

        return "\(selection.displayName) \(formatter.string(from: date))"
    }
}
