import Cocoa

struct Failure: LocalizedError {
    let message: String
    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}

// Best effort when macOS reports a locked or switched-out login session.
func desktopIsActive() -> Bool {
    guard let info = CGSessionCopyCurrentDictionary() as? [String: Any] else { return false }
    return info[kCGSessionOnConsoleKey as String] as? Bool == true &&
        info["CGSSessionScreenIsLocked"] as? Bool != true
}

/// A single user-local lock works across the signed app and SwiftPM development builds.
struct ListenerLock {
    private let fd: Int32
    init?() throws {
        let id = Bundle.main.bundleIdentifier ?? "io.github.occcat.hi-skydive"
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(id + ".lock")
        let handle = open(file.path, O_CREAT | O_RDWR | O_NOFOLLOW | O_CLOEXEC, 0o600)
        guard handle >= 0 else { throw Failure("无法打开监听锁。") }
        guard flock(handle, LOCK_EX | LOCK_NB) == 0 else { close(handle); return nil }
        fd = handle
    }
    func release() { close(fd) }
}
