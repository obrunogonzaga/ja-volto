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

    @Test func startFocus_chosenMinutes_usesThem() {
        var data = FocusData()
        data.focusMinutes = 50
        #expect(data.secondsLeft(at: start) == 3000)
        data.startFocus(at: start)
        #expect(data.endsAt == after(50))
    }

    @Test func focusedMinutes_mixedDurations_sumsRealTime() {
        var data = FocusData()
        data.sessionsByDay = [FocusData.dayKey(after(50)): 2]
        #expect(data.focusedMinutes(on: after(50)) == 50)
        data.focusMinutes = 45
        data.startFocus(at: start)
        data.focusMinutes = 10
        _ = data.advance(at: after(45))
        #expect(data.focusedMinutes(on: after(45)) == 95)
    }

    @Test func decode_focusMinutesOutOfRange_clamps() throws {
        let data = try JSONDecoder().decode(FocusData.self, from: Data(#"{"focusMinutes":900}"#.utf8))
        #expect(data.focusMinutes == 90)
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
        #expect(states.map(\.date) == [after(0.5), after(25), after(30)])
        #expect(states.map(\.data.phase) == [.focus, .rest, .idle])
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
