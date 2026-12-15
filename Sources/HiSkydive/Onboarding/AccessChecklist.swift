import SwiftUI

struct AccessChecklist: View {
    let access: SetupAccess
    let missingModel: Bool

    var body: some View {
        VStack(spacing: 0) {
            ForEach(SetupPermission.allCases, id: \.self) { permission in
                if permission != .microphone { Divider().padding(.leading, 63) }
                let microphone = permission == .microphone
                let restricted = microphone && access.microphone == .restricted
                let request = microphone && access.microphone == .notDetermined
                row(permission.title, detail: restricted ? "麦克风受系统限制，请联系管理员" : permission.detail,
                    symbol: permission.symbol, color: microphone ? .blue : .indigo) {
                    if access.allowed(permission) {
                        Label("已允许", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.system(size: 13, weight: .medium))
                            .accessibilityLabel("\(permission.title)已允许")
                    } else {
                        settingButton(request ? "允许" : "打开设置", name: permission.title,
                                      primary: access.next == permission, action: permission.open)
                    }
                }
            }
            if missingModel {
                Divider().padding(.leading, 63)
                row("英语听写", detail: "在听写语言中添加英语（美国）", symbol: "waveform", color: .teal) {
                    settingButton("打开设置", name: "英语听写", primary: access.authorized) {
                        SetupPermission.openSettings("com.apple.Keyboard-Settings.extension")
                    }
                }
            }
        }
        .background(.primary.opacity(0.035), in: .rect(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(.primary.opacity(0.06)))
        .padding(.horizontal, 30)
    }

    @ViewBuilder
    private func settingButton(_ title: String, name: String, primary: Bool, action: @escaping () -> Void) -> some View {
        let button = Button(title, action: action)
            .controlSize(.regular)
            .accessibilityLabel("\(title) · \(name)")
        if primary { button.buttonStyle(.borderedProminent) }
        else { button.buttonStyle(.bordered) }
    }

    private func row(_ name: String, detail: String, symbol: String, color: Color,
                     @ViewBuilder trailing: () -> some View) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(color.gradient, in: .rect(cornerRadius: 10))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(name).font(.system(size: 14, weight: .semibold))
                Text(detail).font(.system(size: 12)).foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 6)
            trailing()
        }
        .frame(height: 66)
        .padding(.horizontal, 17)
    }
}
