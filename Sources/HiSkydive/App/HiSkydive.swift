import Cocoa

@main
enum HiSkydive {
    @MainActor
    static func main() {
        setbuf(stdout, nil)
        let args = Array(CommandLine.arguments.dropFirst())
        if let launch = SetupLaunch(arguments: args, inBundle: Bundle.main.bundleURL.pathExtension == "app") {
            let app = NSApplication.shared
            let delegate = MenuBar(launch: launch)
            app.delegate = delegate
            app.setActivationPolicy(.regular)
            withExtendedLifetime(delegate) { app.run() }
            return
        }
        Task {
            do {
                try await run(args == ["--listen"] ? [] : args)
                exit(0)
            } catch {
                FileHandle.standardError.write(Data("错误  \(error.localizedDescription)\n".utf8))
                exit(1)
            }
        }
        dispatchMain()
    }
}
