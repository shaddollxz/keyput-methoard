import AppKit
import Carbon
import Cocoa

public struct WindowMessage {
    public let rect: CGRect
    public let name: String
    public let pid: pid_t
    public let isFullScreen: Bool
    public let windowElement: AXUIElement
}

public enum ApplicationErrors: Error, LocalizedError {
    case cantGetAppInfo

    public var errorDescription: String? {
        switch self {
        case .cantGetAppInfo:
            return "cant get current active application info"
        }
    }
}

public func getActiveApplicationWindowInfo() -> Result<WindowMessage, Error> {
    // 1. 获取前台应用
    guard let frontApp = NSWorkspace.shared.frontmostApplication else {
        return .failure(ApplicationErrors.cantGetAppInfo)
    }

    let appName = frontApp.localizedName ?? "Unknown"
    let processId = frontApp.processIdentifier

    // 2. 使用 Accessibility API 获取窗口信息
    let appElement = AXUIElementCreateApplication(processId)
    var value: AnyObject?

    // 获取主窗口
    guard
        AXUIElementCopyAttributeValue(appElement, kAXMainWindowAttribute as CFString, &value)
            == .success,
        let window = value as! AXUIElement?
    else {
        return .failure(ApplicationErrors.cantGetAppInfo)
    }

    // 获取窗口位置
    var positionValue: AnyObject?
    var windowPosition = CGPoint.zero
    guard
        AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &positionValue)
            == .success,
        let position = positionValue as! AXValue?,
        AXValueGetType(position) == .cgPoint
    else {
        return .failure(ApplicationErrors.cantGetAppInfo)
    }
    AXValueGetValue(position, .cgPoint, &windowPosition)

    // 获取窗口大小
    var sizeValue: AnyObject?
    var windowSize = CGSize.zero
    guard
        AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &sizeValue) == .success,
        let size = sizeValue as! AXValue?,
        AXValueGetType(size) == .cgSize
    else {
        return .failure(ApplicationErrors.cantGetAppInfo)
    }
    AXValueGetValue(size, .cgSize, &windowSize)

    // 获取全屏状态
    var fullScreenValue: AnyObject?
    AXUIElementCopyAttributeValue(window, "AXFullScreen" as CFString, &fullScreenValue)
    let isFullScreen = (fullScreenValue as? Bool) ?? false

    return .success(
        WindowMessage(
            rect: CGRect(
                x: windowPosition.x,
                y: windowPosition.y,
                width: windowSize.width,
                height: windowSize.height
            ),
            name: appName,
            pid: processId,
            isFullScreen: isFullScreen,
            windowElement: window
        )
    )
}
