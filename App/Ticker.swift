import AppKit

@MainActor
final class Ticker {
    private let action: () -> Void
    private var timer: Timer?
    private var activity: NSObjectProtocol?

    init(action: @escaping () -> Void) {
        self.action = action
        observe(.NSCalendarDayChanged, in: .default)
        observe(NSWorkspace.didWakeNotification, in: NSWorkspace.shared.notificationCenter)
    }

    func update(isRunning: Bool) {
        guard isRunning != (timer != nil) else { return }
        isRunning ? start() : stop()
    }

    private func start() {
        activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "Sessão em andamento")
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.action() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func stop() {
        timer?.invalidate()
        timer = nil
        activity.map(ProcessInfo.processInfo.endActivity)
        activity = nil
    }

    private func observe(_ name: Notification.Name, in center: NotificationCenter) {
        center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.action() }
        }
    }
}
