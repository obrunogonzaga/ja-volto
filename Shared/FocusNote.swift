import Foundation

struct FocusSession: Codable, Equatable, Identifiable, Sendable {
    let id: UUID
    let startedAt: Date
    let minutes: Int
    var note: String
}

struct TagTotal: Equatable, Identifiable, Sendable {
    let tag: String
    let minutes: Int
    var id: String { tag }
}

enum FocusNote {
    static let maxLength = 120

    static func clean(_ text: String) -> String {
        String(text.replacing(/\s/, with: " ").prefix(maxLength))
    }

    static func tags(in text: String) -> [String] {
        var seen = Set<String>()
        return text.matches(of: pattern).map { $0.output.1.lowercased() }.filter { seen.insert($0).inserted }
    }

    static func toggling(_ tag: String, in text: String) -> String {
        guard tags(in: text).contains(tag) else { return clean(joined(text, "#\(tag)")) }
        let kept = text.replacing(pattern) { $0.output.1.lowercased() == tag ? "" : String($0.output.0) }
        return kept.split(separator: " ").joined(separator: " ")
    }

    private static var pattern: Regex<(Substring, Substring)> { /#([\p{L}\p{N}_\-]+)/ }

    private static func joined(_ text: String, _ tag: String) -> String {
        (text.split(separator: " ").map(String.init) + [tag]).joined(separator: " ")
    }
}

extension FocusData {
    private static let tagSearchDepth = 200

    func recentTags(_ limit: Int) -> [String] {
        var tags: [String] = []
        for session in log.suffix(Self.tagSearchDepth).reversed() {
            tags += FocusNote.tags(in: session.note).filter { !tags.contains($0) }
            if tags.count >= limit { break }
        }
        return Array(tags.prefix(limit))
    }

    func log(onDay key: String) -> [FocusSession] {
        log.reversed().filter { Self.dayKey($0.endedAt) == key }
    }

    func tagTotals(days: Int, until now: Date) -> [TagTotal] {
        let keys = Set(recentDays(days, until: now).map { Self.dayKey($0.day) })
        var totals: [String: Int] = [:]
        for session in log.reversed().prefix(while: { keys.contains(Self.dayKey($0.endedAt)) }) {
            FocusNote.tags(in: session.note).forEach { totals[$0, default: 0] += session.minutes }
        }
        return totals.map { TagTotal(tag: $0.key, minutes: $0.value) }.sorted { ($1.minutes, $0.tag) < ($0.minutes, $1.tag) }
    }
}

extension FocusSession {
    var endedAt: Date { startedAt.addingTimeInterval(TimeInterval(minutes * 60)) }
}
