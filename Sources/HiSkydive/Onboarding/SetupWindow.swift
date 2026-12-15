import SwiftUI

@MainActor
final class SetupWindow: NSObject, NSWindowDelegate {
    private let controller: WakeController
    private let visitedKey = "hasSeenWelcome"
    private var window: NSWindow?
    private var model: SetupModel?

    init(controller: WakeController) {
        self.controller = controller
    }

    func start(_ launch: SetupLaunch) {
        if launch.shouldPresent(hasVisited: UserDefaults.standard.bool(forKey: visitedKey),
                                authorized: SetupAccess.current.authorized) {
            show()
        }
    }

    func show() {
        if window == nil {
            controller.isSettingUp = true
            let model = SetupModel()
            self.model = model
            let view = SetupView(model: model, paused: controller.paused) { [weak self] in
                self?.window?.performClose(nil)
            }
            let window = NSWindow(contentRect: .init(origin: .zero, size: SetupView.size),
                                  styleMask: [.titled, .closable, .fullSizeContentView],
                                  backing: .buffered, defer: false)
            window.title = "Hi Skydive"
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            window.isMovableByWindowBackground = true
            window.isReleasedWhenClosed = false
            window.delegate = self
            let content = NSHostingView(rootView: view)
            content.safeAreaRegions = []
            window.contentView = content
            window.center()
            self.window = window
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    func windowWillClose(_ notification: Notification) {
        model?.stop()
        model = nil
        window = nil
        controller.isSettingUp = false
        UserDefaults.standard.set(true, forKey: visitedKey)
    }
}
