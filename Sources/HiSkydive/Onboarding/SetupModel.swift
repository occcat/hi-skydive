import Foundation
import Observation

enum SetupLaunch {
    case login, manual, setup

    init?(arguments: [String], inBundle: Bool) {
        switch arguments {
        case ["--login"]: self = .login
        case ["--setup"] where inBundle: self = .setup
        case [] where inBundle: self = .manual
        default: return nil
        }
    }

    func shouldPresent(hasVisited: Bool, authorized: Bool) -> Bool {
        switch self {
        case .login: false
        case .manual: !hasVisited || !authorized
        case .setup: true
        }
    }
}

@MainActor @Observable
final class SetupModel {
    enum Practice: Equatable {
        case idle, preparing, listening, matched, retry(String)

        var active: Bool { self == .preparing || self == .listening }
    }

    typealias Listener = @MainActor (_ onReady: @escaping @MainActor () -> Void) async throws -> Detection
    private let listen: Listener
    private(set) var access: SetupAccess
    private(set) var englishModel: Bool?
    private(set) var skydiveRunning: Bool
    private(set) var practice = Practice.idle
    @ObservationIgnored private(set) var trial: Task<Void, Never>?

    init(access: SetupAccess = .current, englishModel: Bool? = nil,
         skydiveRunning: Bool = Skydive.app != nil, listen: @escaping Listener = PracticeSession.listen) {
        self.access = access
        self.englishModel = englishModel
        self.skydiveRunning = skydiveRunning
        self.listen = listen
    }

    var ready: Bool { access.authorized && englishModel == true }

    // SwiftUI owns this task while the window is visible. Recheck the model only when missing.
    func monitor() async {
        while !Task.isCancelled {
            access = .current
            skydiveRunning = Skydive.app != nil
            if englishModel != true { englishModel = await hasEnglishModel() }
            if !ready && practice != .idle { stop() }
            do { try await Task.sleep(for: .seconds(1)) } catch { return }
        }
    }

    func stop() {
        trial?.cancel()
        trial = nil
        practice = .idle
    }

    func tryPhrase() {
        guard ready, !practice.active else { return }
        practice = .preparing
        trial = Task {
            do {
                try Task.checkCancellation()
                let result = try await listen {
                    if !Task.isCancelled { self.practice = .listening }
                }
                guard !Task.isCancelled else { return }
                practice = result == .match ? .matched : .retry("没听清，请靠近麦克风再试一次。")
            } catch {
                guard !Task.isCancelled else { return }
                practice = .retry((error as? Failure)?.message ?? "请检查 Mac 的声音输入，再试一次。")
            }
        }
    }
}
