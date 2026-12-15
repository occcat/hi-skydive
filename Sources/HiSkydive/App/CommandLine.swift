import Cocoa
import AVFoundation

let usage = """
用法  ./run [选项]
  无参数       前台持续监听，语音结束后恢复。Control+C 停止
  --once       听到口令后唤醒一次并退出
  --dry-run    麦克风识别一次，不操作 Skydive
  --file 路径  测试本地音频，不开麦、不操作 Skydive
  --wake       立即尝试进入 Skydive 语音，不监听口令
  --check      只读检查权限、模型和应用状态
"""

func diagnose() async {
    let mic = AVCaptureDevice.authorizationStatus(for: .audio)
    print("麦克风权限\(mic == .authorized ? "已允许" : mic == .notDetermined ? "尚未询问" : "不可用")")
    print("辅助功能权限\(AXIsProcessTrusted() ? "已允许" : "未允许")")
    print("本机 en_US 听写模型\(await hasEnglishModel() ? "可用" : "未找到")")
    print("Skydive \(Skydive.app == nil ? "未运行" : "正在运行")")
    print("Open Skydive \(Skydive.hasShortcut ? "已配置为 Control+Space" : "未确认是 Control+Space")")
    if let app = try? Skydive() { app.diagnose() }
}

func run(_ args: [String]) async throws {
    switch args {
    case ["--help"], ["-h"]: print(usage); return
    case ["--check"]: await diagnose(); return
    case ["--wake"]: try await Skydive().wake(); return
    case [], ["--once"], ["--dry-run"]: break
    default: guard args.count == 2, args[0] == "--file" else { throw Failure(usage) }
    }
    guard await hasEnglishModel() else { throw Failure("未找到本机 en_US 听写模型。脚本不会下载模型。") }
    if args.first == "--file" {
        guard FileManager.default.isReadableFile(atPath: args[1]) else { throw Failure("找不到或无法读取测试音频。") }
        let hit = try await recognize(file: URL(fileURLWithPath: args[1])) == .match
        print(hit ? "命中 Hi Skydive（仅测试）" : "未命中")
        if !hit { exit(2) }
        return
    }

    let mode: WakeController.Mode = args == ["--once"] ? .once : args == ["--dry-run"] ? .dryRun : .continuous
    try await WakeController(mode).start()
}
