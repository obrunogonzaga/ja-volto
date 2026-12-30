import Foundation
import Testing

private let start = Date(timeIntervalSince1970: 1_798_542_000)

private func after(_ minutes: Double) -> Date { start.addingTimeInterval(minutes * 60) }

struct FocusDataTests {
    private func focusing() -> FocusData {
        var data = FocusData()
        data.startFocus(at: start)
        return data
    }

    @Test func startFocus_idle_runsFor25Minutes() {
        #expect(focusing().phase == .focus)
        #expect(focusing().endsAt == after(25))
    }

    @Test func minutesLeft_partialMinute_roundsUp() {
        #expect(focusing().minutesLeft(at: after(8.5)) == 17)
        #expect(focusing().minutesLeft(at: after(24.99)) == 1)
    }

    @Test func advance_beforeEnd_doesNothing() {
        var data = focusing()
        #expect(data.advance(at: after(24)) == nil)
        #expect(data.phase == .focus)
    }

    @Test func advance_atEnd_countsSessionAndStartsBreak() {
        var data = focusing()
        #expect(data.advance(at: after(25)) == .focusCompleted)
        #expect(data.sessions(on: after(25)) == 1)
        #expect(data.phase == .rest)
        #expect(data.endsAt == after(30))
    }

    @Test func advance_longAfterEnd_doesNotCount() {
        var data = focusing()
        #expect(data.advance(at: after(90)) == .focusMissed)
        #expect(data.sessionsByDay.isEmpty)
        #expect(data.phase == .idle)
    }

    @Test func advance_breakEnds_returnsToIdle() {
        var data = focusing()
        _ = data.advance(at: after(25))
        #expect(data.advance(at: after(30)) == .breakCompleted)
        #expect(data.phase == .idle)
    }

    @Test func advance_breakEndsLate_isMissed() {
        var data = focusing()
        _ = data.advance(at: after(25))
        #expect(data.advance(at: after(60)) == .breakMissed)
    }

    @Test func recentDays_mixedLog_fillsEmptyDays() {
        var data = FocusData()
        data.sessionsByDay = [FocusData.dayKey(start): 3]
        #expect(data.recentDays(7, until: start).map(\.sessions) == [0, 0, 0, 0, 0, 0, 3])
    }

    @Test func upcomingStates_focusing_coversFocusBreakAndIdle() {
        let states = focusing().upcomingStates(from: after(0.5))
        #expect(states.count == 31)
        #expect(states.map(\.date) == states.map(\.date).sorted())
        #expect(states[1].date == after(1))
        #expect(states.first { $0.data.phase == .rest }?.date == after(25))
        #expect(states.last?.date == after(30))
        #expect(states.last?.data.phase == .idle)
    }

    @Test func upcomingStates_idle_hasOneState() {
        #expect(FocusData().upcomingStates(from: start).count == 1)
    }

    @Test func decode_olderFile_usesDefaults() throws {
        let data = try JSONDecoder().decode(FocusData.self, from: Data(#"{"sessionsByDay":{"2026-12-29":2}}"#.utf8))
        #expect(data.sessionsByDay["2026-12-29"] == 2)
        #expect(data.blockedApps == BlockedApp.defaults)
    }

    @Test func clock_seconds_formatsMinutesAndSeconds() {
        #expect(Texts.clock(1500) == "25:00")
        #expect(Texts.clock(59.2) == "01:00")
        #expect(Texts.today(1) == "1 sessão hoje")
    }
}
