import Testing
@testable import TimeZoneMenuBarCore

@Suite("Status display configuration")
struct StatusDisplayConfigurationTests {
    @Test("uses only the overlay display to avoid duplicate menu bar clocks")
    func overlayOnlyDisplay() {
        #expect(!StatusDisplayConfiguration.default.usesNativeMenuBarExtra)
    }
}
