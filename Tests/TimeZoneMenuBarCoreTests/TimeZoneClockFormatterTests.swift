import Foundation
import Testing
@testable import TimeZoneMenuBarCore

@Suite("TimeZone clock formatting")
struct TimeZoneClockFormatterTests {
    private let formatter = TimeZoneClockFormatter(locale: Locale(identifier: "en_US_POSIX"))

    @Test("formats Beijing time independently of the system time zone")
    func formatsBeijingTime() throws {
        let date = try #require(ISO8601DateFormatter().date(from: "2026-07-01T00:17:45Z"))
        let selection = try TimeZoneSelection(identifier: "Asia/Shanghai", displayName: "BJ")

        #expect(formatter.menuBarTitle(for: selection, at: date, showsSeconds: false) == "BJ 08:17")
        #expect(formatter.menuBarTitle(for: selection, at: date, showsSeconds: true) == "BJ 08:17:45")
    }

    @Test("uses a readable display name for common and custom identifiers")
    func displayNames() throws {
        let beijing = try TimeZoneSelection(identifier: "Asia/Shanghai")
        let chicago = try TimeZoneSelection(identifier: "America/Chicago")

        #expect(beijing.displayName == "Beijing")
        #expect(chicago.displayName == "Chicago")
    }

    @Test("rejects invalid time zone identifiers")
    func rejectsInvalidIdentifier() {
        #expect(throws: TimeZoneSelectionError.invalidIdentifier("Mars/OlympusMons")) {
            _ = try TimeZoneSelection(identifier: "Mars/OlympusMons")
        }
    }

    @Test("detects when another live instance with the same bundle identifier is running")
    func detectsDuplicateInstance() {
        let policy = SingleInstancePolicy(bundleIdentifier: "local.codex.MenuTimeZoneClock")
        let applications = [
            RunningApplicationSnapshot(
                bundleIdentifier: "local.codex.MenuTimeZoneClock",
                processIdentifier: 100,
                isTerminated: false
            ),
            RunningApplicationSnapshot(
                bundleIdentifier: "local.codex.MenuTimeZoneClock",
                processIdentifier: 200,
                isTerminated: false
            ),
            RunningApplicationSnapshot(
                bundleIdentifier: "com.apple.finder",
                processIdentifier: 300,
                isTerminated: false
            )
        ]

        #expect(policy.shouldTerminateCurrentInstance(currentProcessIdentifier: 200, runningApplications: applications))
    }

    @Test("ignores the current process and terminated instances")
    func ignoresCurrentAndTerminatedInstances() {
        let policy = SingleInstancePolicy(bundleIdentifier: "local.codex.MenuTimeZoneClock")
        let applications = [
            RunningApplicationSnapshot(
                bundleIdentifier: "local.codex.MenuTimeZoneClock",
                processIdentifier: 200,
                isTerminated: false
            ),
            RunningApplicationSnapshot(
                bundleIdentifier: "local.codex.MenuTimeZoneClock",
                processIdentifier: 100,
                isTerminated: true
            )
        ]

        #expect(!policy.shouldTerminateCurrentInstance(currentProcessIdentifier: 200, runningApplications: applications))
    }
}
