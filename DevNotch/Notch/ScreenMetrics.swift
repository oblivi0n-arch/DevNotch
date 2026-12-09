import AppKit

enum NotchStyle: Equatable {
    case notch
    case island
}

/// Notch and menu-bar geometry of a screen. The notch size is derived from the
/// auxiliary top areas on either side of it, so it is zero on Macs without one.
struct ScreenMetrics: Equatable {
    var notchWidth: CGFloat = 0
    var notchHeight: CGFloat = 0
    var menuBarHeight: CGFloat = 24

    var hasNotch: Bool { notchWidth > 0 && notchHeight > 0 }

    static func measure(_ screen: NSScreen) -> ScreenMetrics {
        var metrics = ScreenMetrics()

        metrics.menuBarHeight = max(0, screen.frame.maxY - screen.visibleFrame.maxY)

        if let left = screen.auxiliaryTopLeftArea,
           let right = screen.auxiliaryTopRightArea {
            metrics.notchWidth = max(0, screen.frame.width - left.width - right.width)
            metrics.notchHeight = screen.safeAreaInsets.top
        }

        return metrics
    }
}
