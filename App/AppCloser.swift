import AppKit

@MainActor
struct AppCloser: AppClosing {
    private static let timeout: TimeInterval = 8

    func running(among apps: [BlockedApp]) -> [BlockedApp] {
        apps.filter { !instances(of: $0).isEmpty }
    }

    func close(_ apps: [BlockedApp]) async -> [BlockedApp] {
        apps.flatMap(instances).forEach { $0.terminate() }
        let deadline = Date.now.addingTimeInterval(Self.timeout)
        while !running(among: apps).isEmpty, Date.now < deadline {
            try? await Task.sleep(for: .milliseconds(250))
        }
        return running(among: apps)
    }

    func open(_ apps: [BlockedApp]) async -> [BlockedApp] {
        var failed: [BlockedApp] = []
        for app in apps where await !launch(app) { failed.append(app) }
        return failed
    }

    private func instances(of app: BlockedApp) -> [NSRunningApplication] {
        NSRunningApplication.runningApplications(withBundleIdentifier: app.id).filter { !$0.isTerminated }
    }

    private func launch(_ app: BlockedApp) async -> Bool {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app.id) else { return false }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false
        configuration.addsToRecentItems = false
        return (try? await NSWorkspace.shared.openApplication(at: url, configuration: configuration)) != nil
    }
}
