import Carbon
import Cocoa
import Utils

if NSScreen.screens.count < 2 {
    exit(0)
}

// 1.获得当然激活的 app 信息
var appInfo = try getActiveApplicationWindowInfo().get()

// 2.获得所有屏幕信息
let primaryScreenHeight = NSScreen.screens[0].frame.height
let screens: [NSRect] = NSScreen.screens.map { screen in
    NSRect(
        x: screen.frame.minX,
        y: primaryScreenHeight - screen.frame.maxY,
        width: screen.frame.width,
        height: screen.frame.height
    )
}

// 3.如果当前 app 是全屏的，则缩小它（使用 AX API 退出全屏）
if appInfo.isFullScreen {
    _ = AXUIElementSetAttributeValue(
        appInfo.windowElement, "AXFullScreen" as CFString, kCFBooleanFalse)
    Thread.sleep(forTimeInterval: 0.8)

    // 再重新获得应用信息
    appInfo = try getActiveApplicationWindowInfo().get()
}

// 4.获得当前激活 app 所在屏幕信息
let topLeft = NSPoint(x: appInfo.rect.minX, y: appInfo.rect.minY)
let currentScreenIndex: Array<NSRect>.Index =
    screens.firstIndex(where: { screen in
        return screen.contains(topLeft)
    })
    ?? screens.enumerated().min(by: { left, right in
        let leftDX = max(max(left.element.minX - topLeft.x, 0), topLeft.x - left.element.maxX)
        let leftDY = max(max(left.element.minY - topLeft.y, 0), topLeft.y - left.element.maxY)
        let rightDX = max(max(right.element.minX - topLeft.x, 0), topLeft.x - right.element.maxX)
        let rightDY = max(max(right.element.minY - topLeft.y, 0), topLeft.y - right.element.maxY)
        return leftDX * leftDX + leftDY * leftDY < rightDX * rightDX + rightDY * rightDY
    })?.offset ?? 0
let currentScreen = screens[currentScreenIndex]

// 5.获得下一个屏幕的信息
let nextScreenIndex = currentScreenIndex + 1 == screens.endIndex ? 0 : currentScreenIndex + 1
let nextScreen = screens[nextScreenIndex]

// 6.计算在下一个屏幕的位置
let relativeX = min(max((appInfo.rect.minX - currentScreen.minX) / currentScreen.width, 0), 1)
let relativeY = min(max((appInfo.rect.minY - currentScreen.minY) / currentScreen.height, 0), 1)
let newPosition: NSPoint = NSPoint(
    x: min(
        max(nextScreen.minX + relativeX * nextScreen.width, nextScreen.minX),
        nextScreen.maxX - 1),
    y: min(
        max(nextScreen.minY + relativeY * nextScreen.height, nextScreen.minY),
        nextScreen.maxY - 1)
)

// 7.移动 app 到下一个屏幕
var mutablePosition = newPosition
if let positionValue = AXValueCreate(.cgPoint, &mutablePosition) {
    _ = AXUIElementSetAttributeValue(
        appInfo.windowElement, kAXPositionAttribute as CFString, positionValue)
}
