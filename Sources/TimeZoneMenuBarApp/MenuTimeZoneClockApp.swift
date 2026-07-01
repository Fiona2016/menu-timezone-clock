import AppKit
import TimeZoneMenuBarCore

private enum DefaultsKey {
    static let timeZoneIdentifier = "timeZoneIdentifier"
    static let displayName = "displayName"
    static let showsSeconds = "showsSeconds"
}

/// A common time zone offered in the menu.
/// `barName` is the compact label shown in the menu bar; `menuTitle` is the readable label in the menu.
private struct MenuZone {
    let identifier: String
    let menuTitle: String
    let barName: String
}

private let commonZones: [MenuZone] = [
    MenuZone(identifier: "Asia/Shanghai", menuTitle: "Beijing", barName: "BJ"),
    MenuZone(identifier: "America/Los_Angeles", menuTitle: "Los Angeles", barName: "LA"),
    MenuZone(identifier: "America/New_York", menuTitle: "New York", barName: "NY"),
    MenuZone(identifier: "Europe/London", menuTitle: "London", barName: "LON"),
    MenuZone(identifier: "Asia/Tokyo", menuTitle: "Tokyo", barName: "TYO"),
    MenuZone(identifier: "UTC", menuTitle: "UTC", barName: "UTC")
]

@MainActor
private final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let formatter = TimeZoneClockFormatter(locale: Locale(identifier: "en_US_POSIX"))
    private let defaults = UserDefaults.standard
    private var timer: Timer?

    func applicationWillFinishLaunching(_ notification: Notification) {
        exitIfAnotherInstanceIsRunning()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem?.menu = makeMenu()
        statusItem?.button?.font = NSFont.monospacedDigitSystemFont(
            ofSize: NSFont.systemFontSize,
            weight: .medium
        )

        if defaults.string(forKey: DefaultsKey.timeZoneIdentifier) == nil {
            defaults.set("Asia/Shanghai", forKey: DefaultsKey.timeZoneIdentifier)
            defaults.set("BJ", forKey: DefaultsKey.displayName)
        }

        updateStatusClock()
        timer = Timer.scheduledTimer(
            timeInterval: 1,
            target: self,
            selector: #selector(updateStatusClock),
            userInfo: nil,
            repeats: true
        )
    }

    @objc
    private func updateStatusClock() {
        let identifier = defaults.string(forKey: DefaultsKey.timeZoneIdentifier) ?? "Asia/Shanghai"
        let displayName = defaults.string(forKey: DefaultsKey.displayName)
        let selection = (try? TimeZoneSelection(identifier: identifier, displayName: displayName))
            ?? (try! TimeZoneSelection(identifier: "Asia/Shanghai", displayName: "BJ"))
        let title = formatter.menuBarTitle(
            for: selection,
            at: Date(),
            showsSeconds: defaults.bool(forKey: DefaultsKey.showsSeconds)
        )
        statusItem?.button?.title = title
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        let currentIdentifier = defaults.string(forKey: DefaultsKey.timeZoneIdentifier) ?? "Asia/Shanghai"
        let currentName = defaults.string(forKey: DefaultsKey.displayName) ?? "BJ"

        let header = NSMenuItem(title: "Current: \(currentName)", action: nil, keyEquivalent: "")
        menu.addItem(header)
        menu.addItem(.separator())

        for (index, zone) in commonZones.enumerated() {
            let item = NSMenuItem(
                title: zone.menuTitle,
                action: #selector(selectCommonZone(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.tag = index
            item.state = (zone.identifier == currentIdentifier) ? .on : .off
            menu.addItem(item)
        }

        let custom = NSMenuItem(
            title: "Custom Time Zone…",
            action: #selector(chooseCustomTimeZone),
            keyEquivalent: ""
        )
        custom.target = self
        custom.state = commonZones.contains { $0.identifier == currentIdentifier } ? .off : .on
        menu.addItem(custom)

        menu.addItem(.separator())

        let seconds = NSMenuItem(
            title: "Show Seconds",
            action: #selector(toggleSeconds),
            keyEquivalent: ""
        )
        seconds.target = self
        seconds.state = defaults.bool(forKey: DefaultsKey.showsSeconds) ? .on : .off
        menu.addItem(seconds)

        menu.addItem(.separator())

        menu.addItem(
            NSMenuItem(
                title: "Quit Menu Time Zone Clock",
                action: #selector(NSApplication.terminate(_:)),
                keyEquivalent: "q"
            )
        )
        return menu
    }

    private func apply(identifier: String, displayName: String) {
        defaults.set(identifier, forKey: DefaultsKey.timeZoneIdentifier)
        defaults.set(displayName, forKey: DefaultsKey.displayName)
        updateStatusClock()
        statusItem?.menu = makeMenu()
    }

    @objc
    private func selectCommonZone(_ sender: NSMenuItem) {
        guard commonZones.indices.contains(sender.tag) else { return }
        let zone = commonZones[sender.tag]
        apply(identifier: zone.identifier, displayName: zone.barName)
    }

    @objc
    private func toggleSeconds() {
        defaults.set(!defaults.bool(forKey: DefaultsKey.showsSeconds), forKey: DefaultsKey.showsSeconds)
        updateStatusClock()
        statusItem?.menu = makeMenu()
    }

    @objc
    private func chooseCustomTimeZone() {
        let alert = NSAlert()
        alert.messageText = "Custom Time Zone"
        alert.informativeText = "Enter an IANA time zone identifier, such as Europe/Paris."
        alert.addButton(withTitle: "OK")
        alert.addButton(withTitle: "Cancel")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 240, height: 24))
        input.stringValue = defaults.string(forKey: DefaultsKey.timeZoneIdentifier) ?? ""
        alert.accessoryView = input

        NSApp.activate(ignoringOtherApps: true)
        alert.window.makeFirstResponder(input)

        guard alert.runModal() == .alertFirstButtonReturn else { return }

        let identifier = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let selection = try? TimeZoneSelection(identifier: identifier) else {
            let error = NSAlert()
            error.messageText = "Invalid Time Zone"
            error.informativeText = "\"\(identifier)\" is not a valid IANA time zone identifier."
            error.runModal()
            return
        }

        apply(identifier: selection.identifier, displayName: selection.displayName)
    }
}

@MainActor
private final class MenuBarClockOverlay {
    private let panel: NSPanel
    private let clockView: ClockOverlayView
    private let placement = MenuBarOverlayPlacement()
    private var hasOrderedPanel = false

    init() {
        clockView = ClockOverlayView(frame: NSRect(x: 0, y: 0, width: 76, height: 28))

        panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 76, height: 28),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.backgroundColor = .clear
        panel.contentView = clockView
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true
        panel.isOpaque = false
        panel.level = NSWindow.Level(Int(CGWindowLevelForKey(.statusWindow)) + 1)
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
    }

    func update(title: String) {
        let width = max(72, ceil(ClockOverlayView.width(for: title)) + 12)
        let height: CGFloat = 28
        panel.setContentSize(NSSize(width: width, height: height))
        clockView.frame = NSRect(x: 0, y: 0, width: width, height: height)
        clockView.title = title
        panel.setFrameOrigin(origin(forWidth: width, height: height))
        if hasOrderedPanel {
            panel.orderFrontRegardless()
        } else {
            panel.orderFrontRegardless()
            hasOrderedPanel = true
        }
    }

    private func origin(forWidth width: CGFloat, height: CGFloat) -> NSPoint {
        guard let screen = menuBarScreen() else {
            return NSPoint(x: 0, y: 0)
        }

        let frame = screen.frame
        let firstStatusItemX = firstStatusItemWindowX(in: frame)
        let x = placement.xOrigin(
            screenMinX: frame.minX,
            screenWidth: frame.width,
            overlayWidth: width,
            firstStatusItemX: firstStatusItemX
        )
        let y = frame.maxY - height - 4

        return NSPoint(x: x, y: y)
    }

    private func menuBarScreen() -> NSScreen? {
        NSScreen.screens.first { screen in
            screen.frame.maxY > screen.visibleFrame.maxY
        } ?? NSScreen.main
    }

    private func firstStatusItemWindowX(in screenFrame: NSRect) -> CGFloat? {
        let options = CGWindowListOption(arrayLiteral: .optionOnScreenOnly, .excludeDesktopElements)
        let windows = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? []

        return windows.compactMap { window -> CGFloat? in
            guard
                let owner = window[kCGWindowOwnerName as String] as? String,
                owner != "Window Server",
                owner != "Menu Time Zone Clock",
                let bounds = window[kCGWindowBounds as String] as? [String: CGFloat],
                let x = bounds["X"],
                let y = bounds["Y"],
                let width = bounds["Width"],
                let height = bounds["Height"],
                y == 0,
                height <= 44,
                width <= 120,
                x > screenFrame.midX
            else {
                return nil
            }

            return x
        }
        .min()
    }
}

private final class ClockOverlayView: NSView {
    private static let font = NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .medium)

    var title = "" {
        didSet {
            needsDisplay = true
        }
    }

    override var isOpaque: Bool {
        false
    }

    static func width(for title: String) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [.font: font]
        return NSString(string: title).size(withAttributes: attributes).width
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.black.withAlphaComponent(0.5).setFill()
        bounds.fill()

        let attributes: [NSAttributedString.Key: Any] = [
            .font: Self.font,
            .foregroundColor: NSColor.white
        ]
        let size = NSString(string: title).size(withAttributes: attributes)
        let rect = NSRect(
            x: (bounds.width - size.width) / 2,
            y: (bounds.height - size.height) / 2,
            width: size.width,
            height: size.height
        )
        NSString(string: title).draw(in: rect, withAttributes: attributes)
    }
}

private func exitIfAnotherInstanceIsRunning() {
    guard let bundleIdentifier = Bundle.main.bundleIdentifier else {
        return
    }

    let policy = SingleInstancePolicy(bundleIdentifier: bundleIdentifier)
    let runningApplications = NSWorkspace.shared.runningApplications.map { application in
        RunningApplicationSnapshot(
            bundleIdentifier: application.bundleIdentifier,
            processIdentifier: application.processIdentifier,
            isTerminated: application.isTerminated
        )
    }

    if policy.shouldTerminateCurrentInstance(
        currentProcessIdentifier: ProcessInfo.processInfo.processIdentifier,
        runningApplications: runningApplications
    ) {
        exit(EXIT_SUCCESS)
    }
}

@main
private enum MenuTimeZoneClockApp {
    @MainActor private static let appDelegate = AppDelegate()

    @MainActor
    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        app.delegate = appDelegate
        app.run()
    }
}
