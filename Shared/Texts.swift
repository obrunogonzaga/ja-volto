import Foundation

enum Texts {
    static let locale = Locale(identifier: "pt_BR")
    private static let maxNames = 3

    static func sessions(_ count: Int) -> String { count == 1 ? "1 sessão" : "\(count) sessões" }

    static func today(_ count: Int) -> String { count == 0 ? "Nenhuma sessão hoje" : "\(sessions(count)) hoje" }

    static func minutes(_ count: Int) -> String { count == 1 ? "1 minuto" : "\(count) minutos" }

    static func duration(_ minutes: Int) -> String {
        let (hours, rest) = minutes.quotientAndRemainder(dividingBy: 60)
        guard hours > 0 else { return "\(rest) min" }
        return rest == 0 ? "\(hours) h" : "\(hours) h \(rest) min"
    }

    static func hour(_ date: Date) -> String {
        date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).locale(locale))
    }

    static func clock(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded(.up))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    static func names(_ apps: [BlockedApp]) -> String { list(apps.map(\.name)) }

    static func returning(_ apps: [BlockedApp], at date: Date) -> String {
        guard !apps.isEmpty else { return "Foco até \(hour(date))." }
        return "\(shortNames(apps)) \(apps.count == 1 ? "volta" : "voltam") às \(hour(date))."
    }

    private static func shortNames(_ apps: [BlockedApp]) -> String {
        guard apps.count > maxNames else { return names(apps) }
        let shown = apps.prefix(maxNames - 1).map(\.name)
        return list(shown + ["mais \(apps.count - shown.count)"])
    }

    private static func list(_ items: [String]) -> String {
        items.formatted(.list(type: .and).locale(locale))
    }
}
