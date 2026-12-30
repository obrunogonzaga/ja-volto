import AppKit
import UserNotifications

@MainActor
final class Notifier: NSObject, Notifying {
    private enum ID {
        static let focusEnded = "focusEnded", breakEnded = "breakEnded"
        static let start = "start", skip = "skip"
    }

    private var onStart: () -> Void = {}
    private var onSkipBreak: () -> Void = {}
    private let bell = UNNotificationSound(named: UNNotificationSoundName("sininho.caf"))
    private var center: UNUserNotificationCenter { .current() }

    func activate(onStart: @escaping () -> Void, onSkipBreak: @escaping () -> Void) {
        self.onStart = onStart
        self.onSkipBreak = onSkipBreak
        center.delegate = self
        let start = UNNotificationAction(identifier: ID.start, title: "Começar outra sessão")
        let skip = UNNotificationAction(identifier: ID.skip, title: "Pular pausa")
        center.setNotificationCategories([
            UNNotificationCategory(identifier: ID.focusEnded, actions: [start, skip], intentIdentifiers: []),
            UNNotificationCategory(identifier: ID.breakEnded, actions: [start], intentIdentifiers: []),
        ])
    }

    func prepare() {
        Task { _ = try? await center.requestAuthorization(options: [.alert, .sound]) }
    }

    static func isDenied() async -> Bool {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus == .denied
    }

    func focusCompleted(sessionsToday: Int, breakMinutes: Int) {
        send(ID.focusEnded, title: "Voltei!", body: "Sessão concluída: \(Texts.today(sessionsToday)). Cafezinho de \(breakMinutes) minutos.", sound: bell)
    }

    func breakCompleted() {
        send(ID.breakEnded, title: "Acabou o cafezinho", body: "Aperte ⌥⇧F para a próxima sessão.", sound: .default)
    }

    private func send(_ category: String, title: String, body: String, sound: UNNotificationSound) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = sound
        content.categoryIdentifier = category
        center.removeAllDeliveredNotifications()
        center.add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
    }

    private func handle(_ action: String) {
        switch action {
        case ID.start: onStart()
        case ID.skip: onSkipBreak()
        default: break
        }
    }
}

extension Notifier: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        let action = response.actionIdentifier
        await handle(action)
    }
}
