import SwiftUI

struct SetupView: View {
    static let size = NSSize(width: 508, height: 506)
    let model: SetupModel
    let paused: Bool
    let close: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var headline: String {
        switch model.practice {
        case .idle: "欢迎使用 Hi Skydive"
        case .preparing: "正在准备麦克风…"
        case .listening: "正在听…"
        case .matched: "听到了！"
        case .retry: "练习已暂停"
        }
    }

    private var subtitle: String {
        switch model.practice {
        case .idle: "说一声「Hi Skydive」，就能和 Skydive 对话。"
        case .preparing, .listening: "这次只在本机练习，不会开启语音会话。"
        case .matched: "口令识别成功。下次就可以这样开始对话了。"
        case .retry(let message): message
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            SkyHeader(listening: model.practice == .listening, matched: model.practice == .matched)
                .frame(height: model.englishModel == false ? 116 : 158)
            VStack(spacing: 8) {
                Text(headline)
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            Spacer()
            if model.practice == .idle {
                AccessChecklist(access: model.access, missingModel: model.englishModel == false)
            } else {
                practiceCard
            }
            Spacer()
            footer
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .background(.background)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.22), value: model.practice)
        .task { await model.monitor() }
        .onExitCommand { model.practice.active ? model.stop() : close() }
    }

    private var practiceCard: some View {
        VStack(spacing: 10) {
            Text("“Hi Skydive”")
                .font(.system(size: 32, weight: .semibold, design: .rounded))
                .foregroundStyle(.blue)
            Text(model.practice == .matched ? "等 Skydive 打开麦克风，再说出你的需求。" : "自然地说一遍，然后稍作停顿。")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 133)
        .background(.blue.opacity(0.07), in: .rect(cornerRadius: 18))
        .padding(.horizontal, 30)
    }

    private var footer: some View {
        VStack(spacing: 18) {
            Group {
                if model.practice.active {
                    Label("练习会在 12 秒后自动停止。", systemImage: "timer")
                } else if !model.skydiveRunning {
                    Label("使用前，请先从 ChatGPT 启动 Skydive。", systemImage: "info.circle")
                } else if paused {
                    Label("关闭引导后，可在菜单栏恢复监听。", systemImage: "pause.circle")
                } else {
                    Label("唤醒词仅在本机识别，不保存录音。", systemImage: "lock.shield")
                }
            }
            .font(.system(size: 12))
            .foregroundStyle(.secondary)
            HStack(spacing: 12) {
                if model.practice.active {
                    Button("停止练习", action: model.stop)
                        .keyboardShortcut(.cancelAction)
                } else if model.ready {
                    Button(model.practice == .idle ? "试试口令" : "再试一次", action: model.tryPhrase)
                        .buttonSizing(.flexible)
                    Button(paused || !model.skydiveRunning ? "完成" : "开始使用", action: close)
                        .buttonSizing(.flexible)
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut(.defaultAction)
                } else {
                    Button("稍后设置", action: close)
                        .keyboardShortcut(.cancelAction)
                }
            }
            .controlSize(.large)
            .frame(width: 280, height: 36)
        }
        .padding(.bottom, 28)
    }
}
