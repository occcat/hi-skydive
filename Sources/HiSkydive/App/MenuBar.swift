import Cocoa

@MainActor
final class MenuBar: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let controller = WakeController(.app)
    private let launch: SetupLaunch
    private lazy var setup = SetupWindow(controller: controller)
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let menu = NSMenu()
    private let header = NSMenuItem(title: "Hi Skydive", action: nil, keyEquivalent: "")
    private var toggle: NSMenuItem!
    private var guide: NSMenuItem!

    init(launch: SetupLaunch) {
        self.launch = launch
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let access = SetupAccess.current
        print("Hi Skydive 已启动。麦克风\(access.status(for: .microphone))，辅助功能\(access.status(for: .accessibility))。")
        configureMenus()
        display("正在准备…", false)
        controller.update = { [weak self] in self?.display($0, $1) }
        setup.start(launch)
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

    private func configureMenus() {
        let main = NSMenu()
        let appMenu = NSMenu()
        main.addItem(withTitle: "Hi Skydive", action: nil, keyEquivalent: "").submenu = appMenu
        let welcome = appMenu.addItem(withTitle: "使用引导…", action: #selector(showSetup), keyEquivalent: ",")
        welcome.target = self
        welcome.image = NSImage(systemSymbolName: "sparkles", accessibilityDescription: nil)
        appMenu.addItem(makeSettingsMenu())
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "关闭窗口", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        appMenu.addItem(withTitle: "退出 Hi Skydive", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        NSApp.mainMenu = main

        if let url = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let appIcon = NSImage(contentsOf: url) {
            NSApp.applicationIconImage = appIcon
        }
        let icon = NSApp.applicationIconImage?.copy() as? NSImage
        icon?.size = NSSize(width: 30, height: 30)
        header.image = icon
        header.attributedTitle = NSAttributedString(string: "Hi Skydive", attributes: [.font: NSFont.boldSystemFont(ofSize: 14)])
        header.isEnabled = false
        menu.addItem(header)
        menu.addItem(.separator())
        toggle = action("暂停监听", "pause.circle", #selector(toggleListening))
        menu.addItem(.separator())
        guide = action("使用引导…", "sparkles", #selector(showSetup))
        menu.addItem(makeSettingsMenu())
        menu.addItem(.separator())
        _ = action("退出 Hi Skydive", "power", #selector(quit))
        menu.autoenablesItems = false
        menu.delegate = self
        item.menu = menu
    }

    private func makeSettingsMenu() -> NSMenuItem {
        let privacy = NSMenuItem(title: "权限设置", action: nil, keyEquivalent: "")
        privacy.image = NSImage(systemSymbolName: "hand.raised", accessibilityDescription: nil)
        let submenu = NSMenu(title: privacy.title)
        let access = SetupAccess.current
        for permission in SetupPermission.allCases {
            let entry = submenu.addItem(withTitle: permission.title + "…", action: #selector(openPermission(_:)), keyEquivalent: "")
            entry.target = self
            entry.representedObject = permission
            entry.subtitle = access.status(for: permission)
            entry.image = NSImage(systemSymbolName: permission.symbol, accessibilityDescription: nil)
        }
        submenu.delegate = self
        privacy.submenu = submenu
        return privacy
    }

    private func action(_ title: String, _ image: String, _ selector: Selector) -> NSMenuItem {
        let entry = menu.addItem(withTitle: title, action: selector, keyEquivalent: "")
        entry.target = self
        entry.image = NSImage(systemSymbolName: image, accessibilityDescription: nil)
        return entry
    }

    private func display(_ message: String, _ listening: Bool) {
        print(message)
        header.subtitle = message
        item.button?.image = NSImage(systemSymbolName: listening ? "mic.fill" : "mic.slash",
                                    accessibilityDescription: "Hi Skydive · \(message)")
        item.button?.toolTip = "Hi Skydive · \(message)"
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        if menu !== self.menu {
            let access = SetupAccess.current
            for entry in menu.items {
                if let permission = entry.representedObject as? SetupPermission {
                    entry.subtitle = access.status(for: permission)
                }
            }
            return
        }
        toggle.title = controller.paused ? "恢复监听" : "暂停监听"
        toggle.image = NSImage(systemSymbolName: controller.paused ? "play.circle" : "pause.circle", accessibilityDescription: nil)
        toggle.isEnabled = !controller.isSettingUp
        guide.title = controller.isSettingUp ? "返回使用引导" : "使用引导…"
    }

    @objc private func toggleListening() {
        controller.paused.toggle()
        display(controller.paused ? "正在暂停…" : "正在恢复…", false)
    }

    @objc private func showSetup() { setup.show() }

    @objc private func openPermission(_ sender: NSMenuItem) {
        (sender.representedObject as? SetupPermission)?.open()
    }

    @objc private func quit() { NSApp.terminate(nil) }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if controller.isSettingUp || !SetupAccess.current.authorized { setup.show() }
        else { item.button?.performClick(nil) }
        return false
    }
}
