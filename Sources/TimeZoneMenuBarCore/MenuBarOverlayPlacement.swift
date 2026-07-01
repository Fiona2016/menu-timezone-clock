import CoreGraphics

public struct MenuBarOverlayPlacement {
    private let menuAreaReserveRatio: CGFloat
    private let minimumMenuAreaReserve: CGFloat
    private let statusItemInset: CGFloat
    private let fallbackInset: CGFloat

    public init(
        menuAreaReserveRatio: CGFloat = 0.34,
        minimumMenuAreaReserve: CGFloat = 520,
        statusItemInset: CGFloat = 12,
        fallbackInset: CGFloat = 8
    ) {
        self.menuAreaReserveRatio = menuAreaReserveRatio
        self.minimumMenuAreaReserve = minimumMenuAreaReserve
        self.statusItemInset = statusItemInset
        self.fallbackInset = fallbackInset
    }

    public func xOrigin(
        screenMinX: CGFloat,
        screenWidth: CGFloat,
        overlayWidth: CGFloat,
        firstStatusItemX: CGFloat?
    ) -> CGFloat {
        guard let firstStatusItemX else {
            return max(screenMinX, screenMinX + screenWidth - overlayWidth - 170)
        }

        let gapStart = screenMinX + max(screenWidth * menuAreaReserveRatio, minimumMenuAreaReserve)
        let gapEnd = firstStatusItemX - statusItemInset
        let gapWidth = gapEnd - gapStart

        if gapWidth >= overlayWidth {
            return gapStart + ((gapWidth - overlayWidth) / 2)
        }

        return max(screenMinX, firstStatusItemX - overlayWidth - fallbackInset)
    }
}
