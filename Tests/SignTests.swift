import Foundation
import Testing

struct SignTests {
    private let start = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 29, hour: 15, minute: 0))!
    private let apps = ["Slack", "Mail", "Mensagens", "Discord", "WhatsApp"].map { BlockedApp(id: $0, name: $0) }

    @Test func sign_idle_showsAvailable() {
        #expect(Sign(FocusData()).title == "Tô aqui")
    }

    @Test func sign_focusing_showsReturnTime() {
        var data = FocusData()
        data.startFocus(at: start)
        #expect(Sign(data).title == "Já volto")
        #expect(Sign(data).subtitle == "às 15:25")
    }

    @Test func sign_resting_showsBreakEnd() {
        var data = FocusData()
        data.startFocus(at: start)
        _ = data.advance(at: start.addingTimeInterval(25 * 60))
        #expect(Sign(data).title == "Cafezinho")
        #expect(Sign(data).subtitle == "até 15:30")
    }

    @Test func hour_earlyMorning_keepsLeadingZero() {
        #expect(Texts.hour(Calendar.current.date(bySettingHour: 0, minute: 5, second: 0, of: start)!) == "00:05")
    }

    @Test func returning_appCounts_agreesAndShortens() {
        #expect(Texts.returning([], at: start) == "Foco até 15:00.")
        #expect(Texts.returning(Array(apps.prefix(1)), at: start) == "Slack volta às 15:00.")
        #expect(Texts.returning(Array(apps.prefix(3)), at: start) == "Slack, Mail e Mensagens voltam às 15:00.")
        #expect(Texts.returning(apps, at: start) == "Slack, Mail e mais 3 voltam às 15:00.")
    }

    @Test func groups_counts_splitsInFives() {
        #expect(Tally.groups(0).isEmpty)
        #expect(Tally.groups(5) == [5])
        #expect(Tally.groups(12) == [5, 5, 2])
    }
}
