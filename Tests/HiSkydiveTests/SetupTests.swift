import AVFoundation
import Testing
@testable import HiSkydive

@Test func loginStaysQuietAndManualLaunchGuidesNewUsers() {
    #expect(!SetupLaunch.login.shouldPresent(hasVisited: false, authorized: false))
    #expect(SetupLaunch.manual.shouldPresent(hasVisited: false, authorized: true))
    #expect(SetupLaunch.manual.shouldPresent(hasVisited: true, authorized: false))
    #expect(!SetupLaunch.manual.shouldPresent(hasVisited: true, authorized: true))
    #expect(SetupLaunch.setup.shouldPresent(hasVisited: true, authorized: true))
    #expect(SetupLaunch(arguments: [], inBundle: false) == nil)
    #expect(SetupLaunch(arguments: ["--listen"], inBundle: true) == nil)
    #expect(SetupLaunch(arguments: ["--login"], inBundle: true) == .login)
    #expect(SetupLaunch(arguments: ["--setup"], inBundle: true) == .setup)
}

private let allowed = SetupAccess(microphone: .authorized, accessibility: true)

@Test func permissionOrderSkipsCompletedSteps() {
    #expect(SetupPermission.allCases == [.microphone, .accessibility])
    #expect(SetupAccess(microphone: .notDetermined, accessibility: false).next == .microphone)
    #expect(SetupAccess(microphone: .denied, accessibility: true).next == .microphone)
    #expect(SetupAccess(microphone: .authorized, accessibility: false).next == .accessibility)
    #expect(allowed.authorized)
}

@MainActor @Test func missingRequirementsBlockPractice() {
    for (access, model) in [(allowed, false), (SetupAccess(microphone: .denied, accessibility: true), true)] {
        let guide = SetupModel(access: access, englishModel: model, skydiveRunning: false) { _ in
            Issue.record("Practice reached the microphone without all requirements")
            return .noMatch
        }
        guide.tryPhrase()
        #expect(guide.trial == nil)
        #expect(guide.practice == .idle)
    }
}

@MainActor @Test func practiceCanRetryAndCannotStartTwice() async {
    var attempts = 0
    let guide = SetupModel(access: allowed, englishModel: true, skydiveRunning: false) { ready in
        attempts += 1
        ready()
        return attempts == 1 ? .paused : .match
    }
    guide.tryPhrase()
    guide.tryPhrase()
    #expect(guide.practice == .preparing)
    await guide.trial?.value
    guard case .retry = guide.practice else {
        Issue.record("Expected a retry after timeout")
        return
    }
    guide.tryPhrase()
    await guide.trial?.value
    #expect(guide.practice == .matched)
    #expect(attempts == 2)
}

@MainActor @Test func dismissingPracticeIgnoresLateMatches() async {
    let (started, signal) = AsyncStream<Void>.makeStream()
    let guide = SetupModel(access: allowed, englishModel: true, skydiveRunning: true) { ready in
        ready()
        signal.yield()
        try? await Task.sleep(for: .seconds(5))
        return .match
    }
    guide.tryPhrase()
    let trial = guide.trial
    for await _ in started { break }
    #expect(guide.practice == .listening)
    guide.stop()
    await trial?.value
    #expect(guide.practice == .idle)
}
