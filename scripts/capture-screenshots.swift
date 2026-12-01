#!/usr/bin/env swift
import AppKit
import ApplicationServices

struct CaptureError: LocalizedError {
    let message: String
    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}

func attribute<T>(_ node: AXUIElement, _ key: String) -> T? {
    var result: CFTypeRef?
    guard AXUIElementCopyAttributeValue(node, key as CFString, &result) == .success else { return nil }
    return result as? T
}

func find(_ node: AXUIElement, role: String, label: String? = nil) -> AXUIElement? {
    let nodeRole: String? = attribute(node, kAXRoleAttribute)
    let labels: [String] = [kAXTitleAttribute, kAXDescriptionAttribute].compactMap { attribute(node, $0) }
    if nodeRole == role && (label.map(labels.contains) ?? true) { return node }
    let children: [AXUIElement] = attribute(node, kAXChildrenAttribute) ?? []
    for child in children {
        if let match = find(child, role: role, label: label) { return match }
    }
    return nil
}

func wait<T>(_ description: String, for read: () -> T?) throws -> T {
    for _ in 0..<40 {
        if let value = read() { return value }
        Thread.sleep(forTimeInterval: 0.1)
    }
    throw CaptureError("Could not find " + description)
}

func press(_ element: AXUIElement) throws {
    guard AXUIElementPerformAction(element, kAXPressAction as CFString) == .success else {
        throw CaptureError("Could not press the requested control.")
    }
}

func capture(_ window: AXUIElement, pid: pid_t, to path: String) throws {
    guard let pos: AXValue = attribute(window, kAXPositionAttribute),
          let size: AXValue = attribute(window, kAXSizeAttribute) else {
        throw CaptureError("Could not read the window bounds.")
    }
    var origin = CGPoint.zero
    var dimensions = CGSize.zero
    AXValueGetValue(pos, .cgPoint, &origin)
    AXValueGetValue(size, .cgSize, &dimensions)
    let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], 0) as? [[String: Any]] ?? []
    for item in windows where item[kCGWindowOwnerPID as String] as? pid_t == pid {
        guard let bounds = item[kCGWindowBounds as String] as? NSDictionary,
              let rect = CGRect(dictionaryRepresentation: bounds),
              abs(rect.minX - origin.x) < 2, abs(rect.minY - origin.y) < 2,
              abs(rect.width - dimensions.width) < 2, abs(rect.height - dimensions.height) < 2,
              let id = item[kCGWindowNumber as String] as? Int else { continue }
        let capture = Process()
        capture.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        capture.arguments = ["-x", "-o", "-l", String(id), path]
        try capture.run()
        capture.waitUntilExit()
        guard capture.terminationStatus == 0 else { throw CaptureError("Window capture failed. Check Screen Recording permission for your terminal.") }
        return
    }
    throw CaptureError("Could not match the Prism Window panel to a visible window.")
}

func run() throws {
    guard AXIsProcessTrusted() else { throw CaptureError("Allow Accessibility for the terminal running this script.") }
    guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: "com.mohnya.prismwindow").first else {
        throw CaptureError("Launch Prism Window before capturing.")
    }
    let root = AXUIElementCreateApplication(app.processIdentifier)
    func window(with role: String, label: String) -> AXUIElement? {
        let windows: [AXUIElement] = attribute(root, kAXWindowsAttribute) ?? []
        return windows.first { find($0, role: role, label: label) != nil }
    }
    if window(with: kAXButtonRole, label: "Settings…") == nil {
        guard let bar: AXUIElement = attribute(root, kAXExtrasMenuBarAttribute),
              let item = find(bar, role: kAXMenuBarItemRole) else { throw CaptureError("Missing Prism Window menu bar item.") }
        try press(item)
    }
    let menu = try wait("menu bar panel") { window(with: kAXButtonRole, label: "Settings…") }
    let directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("docs/screenshots")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    Thread.sleep(forTimeInterval: 0.4)
    try capture(menu, pid: app.processIdentifier, to: directory.appendingPathComponent("menu-bar.png").path)
    let settingsButton = try wait("Settings button") { find(menu, role: kAXButtonRole, label: "Settings…") }
    try press(settingsButton)
    let settings = try wait("Settings") { window(with: kAXRadioButtonRole, label: "Rules") }
    let rulesTab = try wait("Rules tab") { find(settings, role: kAXRadioButtonRole, label: "Rules") }
    try press(rulesTab)
    Thread.sleep(forTimeInterval: 0.5)
    try capture(settings, pid: app.processIdentifier, to: directory.appendingPathComponent("settings.png").path)
}

do { try run() } catch {
    FileHandle.standardError.write(Data((error.localizedDescription + "\n").utf8))
    exit(1)
}
