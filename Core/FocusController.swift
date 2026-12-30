import Foundation
import Observation

@MainActor
protocol AppClosing {
    func running(among apps: [BlockedApp]) -> [BlockedApp]
    func close(_ apps: [BlockedApp]) async -> [BlockedApp]
    func open(_ apps: [BlockedApp]) async -> [BlockedApp]
}

@MainActor
protocol Notifying {
    func prepare()
    func focusCompleted(sessionsToday: Int, breakMinutes: Int)
    func breakCompleted()
}

@MainActor
@Observable
final class FocusController {
    private(set) var data: FocusData
    private(set) var now: Date
    private(set) var minutesLeft: Int
    var isAskingConsent = false
    var notice: String?

    @ObservationIgnored var onShowWindow: () -> Void = {}
    @ObservationIgnored var onChange: () -> Void = {}
    @ObservationIgnored private let store: SharedStore
    @ObservationIgnored private let closer: AppClosing
    @ObservationIgnored private let notifier: Notifying
    @ObservationIgnored private let clock: () -> Date
    @ObservationIgnored private var appJob: Task<Void, Never>?

    init(store: SharedStore, closer: AppClosing, notifier: Notifying, clock: @escaping () -> Date = { .now }) {
        self.store = store
        self.closer = closer
        self.notifier = notifier
        self.clock = clock
        store.preserveUnreadableFile()
        let loaded = store.load()
        data = loaded
        now = clock()
        minutesLeft = loaded.minutesLeft(at: clock())
    }

    var secondsLeft: TimeInterval { data.secondsLeft(at: now) }

    func resume() {
        tick()
        reopenApps()
    }

    func start() {
        guard data.phase != .focus else { return onShowWindow() }
        guard data.hasApprovedClosing || data.blockedApps.isEmpty else {
            isAskingConsent = true
            return onShowWindow()
        }
        begin()
    }

    func approveAndStart() {
        isAskingConsent = false
        data.hasApprovedClosing = true
        begin()
    }

    func stop() {
        data.stop()
        commit()
        reopenApps()
    }

    func tick() {
        now = clock()
        var next = data
        let event = next.advance(at: now)
        if event != nil { data = next }
        refreshMinutes()
        guard let event else { return }
        commit()
        handle(event)
    }

    func waitForApps() async {
        await appJob?.value
    }

    private func begin() {
        notice = nil
        notifier.prepare()
        data.startFocus(at: clock())
        commit()
        closeApps()
    }

    private func handle(_ event: FocusEvent) {
        switch event {
        case .focusCompleted:
            notifier.focusCompleted(sessionsToday: data.sessions(on: now), breakMinutes: data.breakMinutes)
            reopenApps()
        case .focusMissed:
            notice = "O Mac estava em repouso ou o app estava fechado quando a sessão terminou, então ela não conta."
            reopenApps()
        case .breakCompleted:
            notifier.breakCompleted()
        case .breakMissed:
            break
        }
    }

    private func commit() {
        now = clock()
        refreshMinutes()
        save()
        onChange()
    }

    private func save() {
        do {
            try store.save(data)
        } catch {
            notice = "Não consegui salvar o registro: \(error.localizedDescription)"
        }
    }

    private func refreshMinutes() {
        let current = data.minutesLeft(at: now)
        if current != minutesLeft { minutesLeft = current }
    }
}

extension FocusController {
    func add(_ app: BlockedApp) {
        guard !data.blockedApps.contains(where: { $0.id == app.id }) else { return }
        data.blockedApps.append(app)
        commit()
    }

    func remove(_ app: BlockedApp) {
        data.blockedApps.removeAll { $0.id == app.id }
        commit()
    }

    func setNote(_ text: String) {
        data.note = FocusNote.clean(text)
        save()
    }

    func editNote(of id: UUID, to text: String) {
        guard let index = data.log.firstIndex(where: { $0.id == id }) else { return }
        data.log[index].note = FocusNote.clean(text)
        save()
    }

    func setFocusMinutes(_ minutes: Int) {
        data.focusMinutes = FocusData.clampedFocus(minutes)
        commit()
    }

    func setBreakMinutes(_ minutes: Int) {
        data.breakMinutes = minutes
        commit()
    }

    func setFloatingSign(_ isShown: Bool) {
        data.showsFloatingSign = isShown
        commit()
    }

    func reopenApps() {
        enqueue { [self] in await reopenPending() }
    }

    private func closeApps() {
        let startedAt = data.startedAt
        enqueue { [self] in await closeBlocked(startedAt: startedAt) }
    }

    private func enqueue(_ job: @escaping @MainActor () async -> Void) {
        let previous = appJob
        appJob = Task {
            await previous?.value
            await job()
        }
    }

    private func closeBlocked(startedAt: Date?) async {
        guard data.phase == .focus, data.startedAt == startedAt else { return }
        let open = closer.running(among: data.blockedApps)
        guard !open.isEmpty else { return }
        data.appsToReopen = data.appsToReopen.filter { !open.contains($0) } + open
        commit()
        let stuck = await closer.close(open)
        guard !stuck.isEmpty, data.phase == .focus else { return }
        notice = "Não fechou: \(Texts.names(stuck)). Veja se há uma pergunta sobre algo não salvo."
    }

    private func reopenPending() async {
        guard data.phase != .focus, !data.appsToReopen.isEmpty else { return }
        let running = closer.running(among: data.appsToReopen)
        let failed = await closer.open(data.appsToReopen.filter { !running.contains($0) })
        data.appsToReopen = failed
        commit()
        if !failed.isEmpty { notice = "Não consegui reabrir: \(Texts.names(failed))." }
    }
}
