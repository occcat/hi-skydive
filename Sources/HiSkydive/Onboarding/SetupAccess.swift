import AVFoundation
import Cocoa

/// The guide and the menu use the same order and the same shortcuts to System Settings.
enum SetupPermission: CaseIterable {
    case microphone, accessibility

    var title: String {
        switch self {
        case .microphone: "麦克风"
        case .accessibility: "辅助功能"
        }
    }

    var symbol: String {
        switch self {
        case .microphone: "mic.fill"
        case .accessibility: "accessibility"
        }
    }

    var detail: String {
        switch self {
        case .microphone: "在这台 Mac 上识别唤醒词"
        case .accessibility: "让 Skydive 在唤醒后进入语音模式"
        }
    }

    @MainActor
    func open() {
        switch self {
        case .microphone:
            if AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined {
                Task { _ = await AVCaptureDevice.requestAccess(for: .audio) }
            } else {
                Self.openSettings("com.apple.preference.security?Privacy_Microphone")
            }
        case .accessibility:
            if !AXIsProcessTrusted() {
                _ = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
            }
            Self.openSettings("com.apple.preference.security?Privacy_Accessibility")
        }
    }

    @MainActor
    static func openSettings(_ pane: String) {
        if let url = URL(string: "x-apple.systempreferences:" + pane) {
            NSWorkspace.shared.open(url)
        }
    }
}

struct SetupAccess: Equatable {
    let microphone: AVAuthorizationStatus
    let accessibility: Bool

    static var current: Self {
        Self(microphone: AVCaptureDevice.authorizationStatus(for: .audio), accessibility: AXIsProcessTrusted())
    }

    func allowed(_ permission: SetupPermission) -> Bool {
        switch permission {
        case .microphone: microphone == .authorized
        case .accessibility: accessibility
        }
    }

    var next: SetupPermission? { SetupPermission.allCases.first { !allowed($0) } }
    var authorized: Bool { next == nil }

    func status(for permission: SetupPermission) -> String {
        if allowed(permission) { return "已允许" }
        if permission == .microphone {
            if microphone == .notDetermined { return "待授权" }
            if microphone == .restricted { return "受系统限制" }
        }
        return "未开启"
    }
}
