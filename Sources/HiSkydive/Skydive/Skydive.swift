import Cocoa

struct Skydive {
    static let id = "com.openai.sky.dive"
    static var app: NSRunningApplication? {
        NSRunningApplication.runningApplications(withBundleIdentifier: id).first
    }
    static var hasShortcut: Bool {
        guard let data = UserDefaults(suiteName: "com.openai.Tinysky")?.data(forKey: "skydive.launcherShortcut"),
              let key = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return false }
        return key["keyCode"] as? Int == 49 && key["modifiers"] as? Int == 262144
    }

    private let root: AXUIElement
    init() throws {
        guard let app = Self.app else { throw Failure("请先从 ChatGPT 启动 Skydive，并保持它在后台运行。") }
        guard AXIsProcessTrusted() else {
            throw Failure("需要辅助功能权限。请检查运行此命令的终端是否已获授权。")
        }
        root = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(root, 0.6)
    }

    private func item(_ title: String) -> AXUIElement? {
        guard let bar = root.value("AXMenuBar"), CFGetTypeID(bar) == AXUIElementGetTypeID() else { return nil }
        let session = (bar as! AXUIElement).children.first { $0.named("Session") }
        return session?.children.first?.children.first {
            $0.value("AXRole") as? String == "AXMenuItem" && $0.named(title)
        }
    }

    private var launcher: AXUIElement? {
        (root.value("AXWindows") as? [AXUIElement])?.first { $0.named("Skydive Launcher") }
    }

    // Use only Skydive's own controls. In particular, never toggle an existing session.
    enum State: String {
        case closed = "未显示面板", text = "文本面板", connecting = "语音连接中"
        case compact = "紧凑语音面板", listening = "麦克风已开启", muted = "麦克风已静音"
        case active = "已有语音会话"
        var busy: Bool { self != .closed && self != .text }
    }
    var state: State {
        let window = launcher
        let buttons = window?.buttons() ?? []
        func has(_ label: String) -> Bool { buttons.contains { $0.named(label) } }
        if has("Mute microphone") { return .listening }
        if has("Unmute microphone") { return .muted }
        if has("Cancel voice connection") { return .connecting }
        if has("Expand voice input") { return .compact }
        if has("Speak to Skydive") { return .text }
        if item("Stop Voice") != nil { return .active }
        return window == nil ? .closed : .text
    }

    func diagnose() {
        print("Skydive 当前状态为\(state.rawValue)")
        print("Session → Start Voice \(item("Start Voice") != nil ? "可见" : "不可见")")
    }

    private func openComposer() throws {
        if let show = item("Show Composer") {
            try show.press("Show Composer")
            return
        }
        guard Self.app != nil, Self.hasShortcut, CGPreflightPostEventAccess(),
              let down = CGEvent(keyboardEventSource: nil, virtualKey: 49, keyDown: true),
              let up = CGEvent(keyboardEventSource: nil, virtualKey: 49, keyDown: false) else {
            throw Failure("无法确认 Control+Space 或发送权限，未发送按键。")
        }
        down.flags = .maskControl
        up.flags = .maskControl
        down.post(tap: .cghidEventTap)
        usleep(40_000)
        up.post(tap: .cghidEventTap)
        print("已发送 Control+Space，请留意输入法快捷键冲突。")
    }

    func wake() async throws {
        guard desktopIsActive() else { throw Failure("当前桌面不可用，未唤醒。") }
        let before = state
        if before.busy {
            print("Skydive \(before.rawValue)，保留现状。")
            return
        }
        var requested = false
        if let start = item("Start Voice") {
            try start.press("Session → Start Voice")
            requested = true
        } else if before == .closed {
            try openComposer()
        }

        // A closed composer can start in compact mode. Expand it to see the real mic state.
        var expanded = false
        for _ in 0..<60 {
            try await Task.sleep(for: .milliseconds(160))
            switch state {
            case .listening:
                print("Skydive 已显示 Mute microphone，现在可以说话。")
                return
            case .muted:
                print("Skydive 已静音，保留原状。需要时请手动取消静音。")
                return
            case .compact where !expanded:
                if let button = launcher?.buttons().first(where: { $0.named("Expand voice input") }) {
                    expanded = true
                    try button.press("Expand voice input")
                }
            case .text where !requested:
                if let button = launcher?.buttons().first(where: { $0.named("Speak to Skydive") }) {
                    requested = true
                    try button.press("Speak to Skydive")
                }
            default: break
            }
        }
        throw Failure("当前为\(state.rawValue)，未确认麦克风开启。请查看 Skydive，必要时点 Speak to Skydive。")
    }
}
