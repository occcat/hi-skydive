import Cocoa
import AVFoundation

@MainActor
final class MenuBar: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let controller = WakeController(.app)
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private let status = NSMenuItem(title: "正在准备…", action: nil, keyEquivalent: "")
    private var toggle: NSMenuItem!
    private var permission: NSMenuItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        print("Hi Skydive 已启动。辅助功能\(AXIsProcessTrusted() ? "已允许" : "未允许")，麦克风\(AVCaptureDevice.authorizationStatus(for: .audio) == .authorized ? "已允许" : "未允许")。")
        let main = NSMenu()
        let appMenu = NSMenu()
        main.addItem(withTitle: "Hi Skydive", action: nil, keyEquivalent: "").submenu = appMenu
        appMenu.addItem(withTitle: "退出 Hi Skydive", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        NSApp.mainMenu = main
        let header = NSMenuItem(title: "Hi Skydive", action: nil, keyEquivalent: "")
        if let url = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let appIcon = NSImage(contentsOf: url) {
            NSApp.applicationIconImage = appIcon
        }
        let icon = NSApp.applicationIconImage?.copy() as? NSImage
        icon?.size = NSSize(width: 24, height: 24)
        header.image = icon
        header.attributedTitle = NSAttributedString(string: "Hi Skydive", attributes: [.font: NSFont.boldSystemFont(ofSize: 14)])
        menu.addItem(header)
        menu.addItem(status)
        menu.addItem(.separator())
        toggle = action("暂停监听", "pause.circle", #selector(toggleListening))
        permission = action("检查权限…", "hand.raised", #selector(requestPermission))
        menu.addItem(.separator())
        _ = action("退出 Hi Skydive", "power", #selector(quit))
        menu.delegate = self
        item.menu = menu
        display("正在准备…", false)
        controller.update = { [weak self] in self?.display($0, $1) }
        Task {
            while !Task.isCancelled {
                if await hasEnglishModel() {
                    do { try await controller.start() }
                    catch { display("音频中断，稍后重试", false); print(error.localizedDescription) }
                } else { display("缺少本机英文听写模型", false) }
                try? await Task.sleep(for: .seconds(15))
            }
        }
    }

    private func action(_ title: String, _ image: String, _ selector: Selector) -> NSMenuItem {
        let entry = menu.addItem(withTitle: title, action: selector, keyEquivalent: "")
        entry.target = self
        entry.image = NSImage(systemSymbolName: image, accessibilityDescription: nil)
        return entry
    }

    private func display(_ message: String, _ listening: Bool) {
        print(message)
        status.title = message
        item.button?.image = NSImage(systemSymbolName: listening ? "mic.fill" : "mic.slash",
                                    accessibilityDescription: "Hi Skydive · \(message)")
        item.button?.toolTip = "Hi Skydive · \(message)"
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        toggle.title = controller.paused ? "恢复监听" : "暂停监听"
        toggle.image = NSImage(systemSymbolName: controller.paused ? "play.circle" : "pause.circle", accessibilityDescription: nil)
        permission.isHidden = AXIsProcessTrusted() && AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
        permission.title = !AXIsProcessTrusted() ? "允许辅助功能…" : "允许麦克风…"
    }

    @objc private func toggleListening() {
        controller.paused.toggle()
        display(controller.paused ? "正在暂停…" : "正在恢复…", false)
    }

    @objc private func requestPermission() {
        if !AXIsProcessTrusted() {
            _ = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
            showPrivacyPane("Accessibility")
        } else if AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined {
            Task { _ = await AVCaptureDevice.requestAccess(for: .audio) }
        } else {
            showPrivacyPane("Microphone")
        }
    }

    private func showPrivacyPane(_ name: String) {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_\(name)") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func quit() { NSApp.terminate(nil) }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        item.button?.performClick(nil)
        return false
    }
}
