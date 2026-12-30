import AppKit

struct InstalledApp: Identifiable, Sendable {
    let id: String
    let name: String
    let url: URL

    var blocked: BlockedApp { BlockedApp(id: id, name: name) }
}

enum InstalledApps {
    private static let folders = ["/Applications", "/Applications/Utilities", "/System/Applications", "\(NSHomeDirectory())/Applications"]
    private static let excludedIDs: Set = ["com.apple.finder", "com.apple.systempreferences"]

    @concurrent
    static func load() async -> [InstalledApp] {
        let found = folders.flatMap(apps(in:)).filter { !excludedIDs.contains($0.id) && $0.id != Bundle.main.bundleIdentifier }
        let unique = Dictionary(found.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return unique.values.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    static func icon(for id: String) -> NSImage {
        let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id)
        return url.map { NSWorkspace.shared.icon(forFile: $0.path) } ?? NSWorkspace.shared.icon(for: .application)
    }

    private static func apps(in folder: String) -> [InstalledApp] {
        let urls = (try? FileManager.default.contentsOfDirectory(at: URL(filePath: folder), includingPropertiesForKeys: nil)) ?? []
        return urls.filter { $0.pathExtension == "app" }.compactMap(makeApp)
    }

    private static func makeApp(_ url: URL) -> InstalledApp? {
        guard let id = Bundle(url: url)?.bundleIdentifier else { return nil }
        let name = FileManager.default.displayName(atPath: url.path).replacing(/\.app$/, with: "")
        return InstalledApp(id: id, name: name, url: url)
    }
}
