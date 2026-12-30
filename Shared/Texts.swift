import Foundation

enum Texts {
    static let locale = Locale(identifier: "pt_BR")

    static func sessions(_ count: Int) -> String { count == 1 ? "1 sessão" : "\(count) sessões" }

    static func today(_ count: Int) -> String { count == 0 ? "Nenhuma sessão hoje" : "\(sessions(count)) hoje" }

    static func minutes(_ count: Int) -> String { count == 1 ? "1 minuto" : "\(count) minutos" }

    static func clock(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded(.up))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    static func names(_ apps: [BlockedApp]) -> String {
        apps.map(\.name).formatted(.list(type: .and).locale(locale))
    }
}
