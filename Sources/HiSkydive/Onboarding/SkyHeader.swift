import SwiftUI

struct SkyHeader: View {
    let listening: Bool
    let matched: Bool
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            let dark = scheme == .dark
            LinearGradient(colors: dark ? [Color(red: 0.08, green: 0.19, blue: 0.36), .clear]
                                        : [Color(red: 0.68, green: 0.87, blue: 1), .clear],
                           startPoint: .top, endPoint: .bottom)
            Canvas { context, size in
                // Two soft banks of clouds frame the same sky as the disk image.
                let clouds: [(CGFloat, CGFloat, CGFloat)] = [
                    (0, 0.71, 65), (0.14, 0.91, 49), (0.27, 1.03, 37),
                    (0.74, 1.05, 51), (0.88, 0.92, 58), (1.05, 0.75, 82)
                ]
                for offset: CGFloat in [-22, 0] {
                    var path = Path()
                    for (x, y, radius) in clouds {
                        path.addEllipse(in: CGRect(x: x * size.width - radius, y: y * size.height - radius + offset,
                                                   width: 2 * radius, height: 2 * radius))
                    }
                    context.fill(path, with: .color(.white.opacity(dark ? 0.06 : 0.52)))
                }
                for (x, y, r): (CGFloat, CGFloat, CGFloat) in [(0.19, 0.27, 5), (0.32, 0.76, 4), (0.76, 0.21, 6), (0.87, 0.53, 4)] {
                    let point = CGPoint(x: x * size.width, y: y * size.height)
                    var star = Path()
                    star.move(to: CGPoint(x: point.x, y: point.y - r))
                    for (dx, dy): (CGFloat, CGFloat) in [(1, 0), (0, 1), (-1, 0), (0, -1)] {
                        star.addQuadCurve(to: CGPoint(x: point.x + dx * r, y: point.y + dy * r), control: point)
                    }
                    context.fill(star, with: .color(.white))
                }
            }
            .mask(LinearGradient(stops: [.init(color: .black, location: 0.72), .init(color: .clear, location: 1)],
                                 startPoint: .top, endPoint: .bottom))

            HStack(spacing: 15) {
                waveform
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 116, height: 116)
                    .shadow(color: .blue.opacity(0.18), radius: 12, y: 6)
                    .overlay(alignment: .bottomTrailing) {
                        if matched {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 32, weight: .medium))
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(.white, .green)
                                .padding(8)
                        }
                    }
                waveform.scaleEffect(x: -1)
            }
            .padding(.top, 12)
        }
        .accessibilityHidden(true)
    }

    private var waveform: some View {
        let animate = listening && !reduceMotion
        return TimelineView(.animation(minimumInterval: 1.0 / 24, paused: !animate)) { frame in
            HStack(spacing: 5) {
                ForEach(Array([5, 12, 23, 38, 20, 29, 12, 6].enumerated()), id: \.offset) { index, height in
                    let phase = frame.date.timeIntervalSinceReferenceDate * 7 + Double(index) * 1.2
                    Capsule()
                        .fill(.blue.opacity(0.7))
                        .frame(width: 4, height: CGFloat(height))
                        .scaleEffect(y: animate ? 1 + 0.45 * sin(phase) : 1)
                }
            }
        }
    }
}
