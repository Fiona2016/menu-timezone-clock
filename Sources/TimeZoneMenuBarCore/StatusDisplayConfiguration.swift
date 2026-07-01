public struct StatusDisplayConfiguration: Sendable {
    public let usesNativeMenuBarExtra: Bool

    public static let `default` = StatusDisplayConfiguration(usesNativeMenuBarExtra: false)

    public init(usesNativeMenuBarExtra: Bool) {
        self.usesNativeMenuBarExtra = usesNativeMenuBarExtra
    }
}
