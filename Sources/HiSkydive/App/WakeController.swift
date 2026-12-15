import Cocoa
import AVFoundation

/// All launch modes share the microphone handoff and protection against duplicate listeners.
@MainActor
final class WakeController {
    enum Mode { case app, continuous, once, dryRun }
    let mode: Mode
    var isSettingUp = false { didSet { previous = "" } }
    var paused = false { didSet { previous = "" } }
    var update: (String, Bool) -> Void = { message, _ in print(message) }
    private var previous = ""
    private func report(_ message: String, listening: Bool = false) {
        guard previous != message else { return }
        previous = message
        update(message, listening)
    }

    init(_ mode: Mode) { self.mode = mode }

    private func waitingFor() -> String? {
        if isSettingUp { return "正在设置 Hi Skydive" }
        if paused { return "已暂停监听" }
        if !desktopIsActive() { return "等待桌面解锁" }
        if mode != .dryRun {
            if !AXIsProcessTrusted() { return "需要辅助功能权限" }
            if Skydive.app == nil { return "等待 Skydive 启动" }
            guard let target = try? Skydive() else { return "等待 Skydive 就绪" }
            if target.state.busy { return "Skydive 正在使用语音" }
        }
        if AVCaptureDevice.authorizationStatus(for: .audio) != .authorized { return "需要麦克风权限" }
        return nil
    }

    func start() async throws {
        if mode != .app {
            if mode != .dryRun { _ = try Skydive() }
            if AVCaptureDevice.authorizationStatus(for: .audio) == .notDetermined {
                _ = await AVCaptureDevice.requestAccess(for: .audio)
            }
            guard AVCaptureDevice.authorizationStatus(for: .audio) == .authorized else {
                throw Failure("缺少麦克风权限，请检查运行命令的终端是否已获授权。")
            }
        }
        while !Task.isCancelled {
            if let message = waitingFor() {
                report(message)
                try await Task.sleep(for: .seconds(2))
                continue
            }
            guard let lock = try ListenerLock() else {
                if mode != .app { throw Failure("已有一个监听器，请先在菜单栏暂停 Hi Skydive。") }
                report("其他实例正在监听")
                try await Task.sleep(for: .seconds(2))
                continue
            }
            let detection: Detection
            do {
                defer { lock.release() }
                detection = try await recognize(file: nil, pause: {
                    self.waitingFor() != nil
                }, ready: {
                    self.report("正在监听 Hi Skydive", listening: true)
                })
            }
            switch detection {
            case .noMatch: throw Failure("识别已中断，请检查音频输入。")
            case .paused: continue
            case .match: break
            }
            report("已识别口令，已释放麦克风")
            if mode == .dryRun { return }
            if waitingFor() != nil { continue }
            if mode == .once { try await Skydive().wake(); return }
            do { try await Skydive().wake() }
            catch { report("本次唤醒未确认，请检查 Skydive"); print(error.localizedDescription) }
            try await Task.sleep(for: .seconds(4))
        }
    }
}
