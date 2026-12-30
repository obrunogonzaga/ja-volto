import Foundation

enum Phase: String, Codable, Sendable {
    case idle, focus, rest
}

enum FocusEvent: Equatable, Sendable {
    case focusCompleted, focusMissed, breakCompleted, breakMissed
}

struct BlockedApp: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let name: String

    static let defaults = [
        BlockedApp(id: "com.tinyspeck.slackmacgap", name: "Slack"),
        BlockedApp(id: "com.apple.mail", name: "Mail"),
        BlockedApp(id: "com.apple.MobileSMS", name: "Mensagens"),
    ]
}

struct DayCount: Identifiable, Equatable, Sendable {
    let day: Date
    let sessions: Int
    var id: Date { day }
}

struct FocusData: Codable, Equatable, Sendable {
    static let defaultFocusMinutes = 25
    static let focusRange = 5...90
    static let focusStep = 5
    static let lateTolerance: TimeInterval = 120

    var phase = Phase.idle
    var startedAt: Date?
    var endsAt: Date?
    var focusMinutes = Self.defaultFocusMinutes
    var breakMinutes = 5
    var hasApprovedClosing = false
    var showsFloatingSign = true
    var blockedApps = BlockedApp.defaults
    var appsToReopen: [BlockedApp] = []
    var sessionsByDay: [String: Int] = [:]
    var minutesByDay: [String: Int] = [:]
    var note = ""
    var log: [FocusSession] = []

    init() {}

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        phase = try values.decodeIfPresent(Phase.self, forKey: .phase) ?? .idle
        startedAt = try values.decodeIfPresent(Date.self, forKey: .startedAt)
        endsAt = try values.decodeIfPresent(Date.self, forKey: .endsAt)
        focusMinutes = Self.clampedFocus(try values.decodeIfPresent(Int.self, forKey: .focusMinutes) ?? Self.defaultFocusMinutes)
        breakMinutes = try values.decodeIfPresent(Int.self, forKey: .breakMinutes) ?? 5
        hasApprovedClosing = try values.decodeIfPresent(Bool.self, forKey: .hasApprovedClosing) ?? false
        showsFloatingSign = try values.decodeIfPresent(Bool.self, forKey: .showsFloatingSign) ?? true
        blockedApps = try values.decodeIfPresent([BlockedApp].self, forKey: .blockedApps) ?? BlockedApp.defaults
        appsToReopen = try values.decodeIfPresent([BlockedApp].self, forKey: .appsToReopen) ?? []
        sessionsByDay = try values.decodeIfPresent([String: Int].self, forKey: .sessionsByDay) ?? [:]
        minutesByDay = try values.decodeIfPresent([String: Int].self, forKey: .minutesByDay) ?? [:]
        note = try values.decodeIfPresent(String.self, forKey: .note) ?? ""
        log = try values.decodeIfPresent([FocusSession].self, forKey: .log) ?? []
    }
}

extension FocusData {
    mutating func startFocus(at now: Date) {
        run(.focus, from: now, minutes: focusMinutes)
    }

    mutating func stop() {
        phase = .idle
        startedAt = nil
        endsAt = nil
    }

    mutating func advance(at now: Date) -> FocusEvent? {
        guard phase != .idle, let endsAt, now >= endsAt else { return nil }
        let isLate = now.timeIntervalSince(endsAt) > Self.lateTolerance
        return phase == .focus ? finishFocus(at: now, isLate: isLate) : finishBreak(isLate: isLate)
    }

    func secondsLeft(at now: Date) -> TimeInterval {
        guard let endsAt else { return TimeInterval(focusMinutes * 60) }
        return max(0, endsAt.timeIntervalSince(now))
    }

    func minutesLeft(at now: Date) -> Int {
        max(1, Int((secondsLeft(at: now) / 60).rounded(.up)))
    }

    static func clampedFocus(_ minutes: Int) -> Int {
        min(max(minutes, focusRange.lowerBound), focusRange.upperBound)
    }

    private var currentMinutes: Int {
        guard let startedAt, let endsAt else { return focusMinutes }
        return Int((endsAt.timeIntervalSince(startedAt) / 60).rounded())
    }

    private mutating func run(_ newPhase: Phase, from now: Date, minutes: Int) {
        phase = newPhase
        startedAt = now
        endsAt = now.addingTimeInterval(TimeInterval(minutes * 60))
    }

    private mutating func finishFocus(at now: Date, isLate: Bool) -> FocusEvent {
        guard !isLate else {
            stop()
            return .focusMissed
        }
        minutesByDay[Self.dayKey(now)] = focusedMinutes(on: now) + currentMinutes
        sessionsByDay[Self.dayKey(now), default: 0] += 1
        log.append(FocusSession(id: UUID(), startedAt: startedAt ?? now, minutes: currentMinutes, note: note.trimmingCharacters(in: .whitespaces)))
        run(.rest, from: now, minutes: breakMinutes)
        return .focusCompleted
    }

    private mutating func finishBreak(isLate: Bool) -> FocusEvent {
        stop()
        return isLate ? .breakMissed : .breakCompleted
    }
}

extension FocusData {
    static func dayKey(_ date: Date, calendar: Calendar = .current) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    func sessions(on date: Date) -> Int {
        sessionsByDay[Self.dayKey(date)] ?? 0
    }

    func focusedMinutes(on date: Date) -> Int {
        minutesByDay[Self.dayKey(date)] ?? sessions(on: date) * Self.defaultFocusMinutes
    }

    func recentDays(_ count: Int, until now: Date, calendar: Calendar = .current) -> [DayCount] {
        let today = calendar.startOfDay(for: now)
        return (0..<count).reversed().compactMap { offset in
            calendar.date(byAdding: .day, value: -offset, to: today).map { DayCount(day: $0, sessions: sessions(on: $0)) }
        }
    }

    func upcomingStates(from now: Date) -> [(date: Date, data: FocusData)] {
        var state = self
        _ = state.advance(at: now)
        var states = [(date: now, data: state)]
        while let end = state.endsAt {
            _ = state.advance(at: end)
            states.append((end, state))
        }
        return states
    }
}
