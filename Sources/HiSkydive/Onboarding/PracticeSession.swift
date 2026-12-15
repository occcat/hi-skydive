import Foundation

/// The practice path stops at detection and never invokes Skydive.wake().
@MainActor
enum PracticeSession {
    private static func checkSession() throws {
        try Task.checkCancellation()
        guard desktopIsActive(), SetupAccess.current.authorized else { throw Failure("请解锁 Mac 并检查权限。") }
        if Skydive.app != nil, try Skydive().state.busy {
            throw Failure("Skydive 正在通话，结束后再来试试。")
        }
    }

    static func listen(onReady: @escaping @MainActor () -> Void) async throws -> Detection {
        // The background listener can take up to two seconds to release its microphone.
        let deadline = ContinuousClock.now + .seconds(3)
        while ContinuousClock.now < deadline {
            try checkSession()
            if let lock = try ListenerLock() {
                defer { lock.release() }
                var end: ContinuousClock.Instant?
                return try await recognize(file: nil, pause: {
                    try checkSession()
                    return end.map { .now >= $0 } ?? false
                }, ready: {
                    guard !Task.isCancelled else { return }
                    onReady()
                    end = .now + .seconds(12)
                })
            }
            try await Task.sleep(for: .milliseconds(200))
        }
        throw Failure("另一个监听器正在使用麦克风，请稍后再试。")
    }
}
