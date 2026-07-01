import CoreGraphics
import Testing
@testable import TimeZoneMenuBarCore

@Suite("Menu bar overlay placement")
struct MenuBarOverlayPlacementTests {
    @Test("centers the overlay in the empty gap after the app menus")
    func centersOverlayInMenuBarGap() {
        let placement = MenuBarOverlayPlacement(
            menuAreaReserveRatio: 0.34,
            minimumMenuAreaReserve: 520,
            statusItemInset: 12,
            fallbackInset: 8
        )

        let x = placement.xOrigin(
            screenMinX: 0,
            screenWidth: 1512,
            overlayWidth: 78,
            firstStatusItemX: 874
        )

        #expect(x == 652)
    }

    @Test("falls back to the left side of status items when the gap is too small")
    func fallsBackWhenGapIsTooSmall() {
        let placement = MenuBarOverlayPlacement(
            menuAreaReserveRatio: 0.34,
            minimumMenuAreaReserve: 520,
            statusItemInset: 12,
            fallbackInset: 8
        )

        let x = placement.xOrigin(
            screenMinX: 0,
            screenWidth: 1024,
            overlayWidth: 90,
            firstStatusItemX: 580
        )

        #expect(x == 482)
    }
}
