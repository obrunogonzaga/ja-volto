import Foundation

struct SharedStore: Sendable {
    let fileURL: URL

    static let appGroup = SharedStore(fileURL: groupFolder.appending(path: "foco.json"))

    private static var groupFolder: URL {
        let group = Bundle.main.object(forInfoDictionaryKey: "FocusAppGroup") as? String ?? ""
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)
            ?? URL.applicationSupportDirectory.appending(path: "JaVolto")
    }

    func load() -> FocusData {
        guard let content = try? Data(contentsOf: fileURL) else { return FocusData() }
        return (try? JSONDecoder().decode(FocusData.self, from: content)) ?? FocusData()
    }

    func save(_ data: FocusData) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(data).write(to: fileURL, options: .atomic)
    }

    func preserveUnreadableFile() {
        guard let content = try? Data(contentsOf: fileURL),
              (try? JSONDecoder().decode(FocusData.self, from: content)) == nil else { return }
        let backup = fileURL.deletingPathExtension().appendingPathExtension("\(Int(Date.now.timeIntervalSince1970)).bak")
        try? FileManager.default.copyItem(at: fileURL, to: backup)
    }
}
