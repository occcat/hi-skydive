import Cocoa

extension AXUIElement {
    func value(_ name: String) -> AnyObject? {
        var result: CFTypeRef?
        guard AXUIElementCopyAttributeValue(self, name as CFString, &result) == .success else { return nil }
        return result
    }
    var children: [AXUIElement] { value("AXChildren") as? [AXUIElement] ?? [] }
    func named(_ label: String) -> Bool {
        ["AXTitle", "AXDescription", "AXHelp"].contains { value($0) as? String == label }
    }
    func press(_ label: String) throws {
        guard value("AXEnabled") as? Bool != false,
              AXUIElementPerformAction(self, kAXPressAction as CFString) == .success else {
            throw Failure("无法操作 Skydive 的 \(label)，请检查辅助功能权限和面板状态。")
        }
        print("已调用 Skydive 的 \(label)")
    }
    func buttons(depth: Int = 0) -> [AXUIElement] {
        guard depth < 10 else { return [] }
        if value("AXRole") as? String == "AXButton" { return [self] }
        return children.flatMap { $0.buttons(depth: depth + 1) }
    }
}
