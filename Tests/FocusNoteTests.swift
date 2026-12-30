import Foundation
import Testing

struct FocusNoteTests {
    private let start = Date(timeIntervalSince1970: 1_798_542_000)

    private func completing(_ notes: [String], every days: Double = 0) -> FocusData {
        var data = FocusData()
        for (index, note) in notes.enumerated() {
            let begin = start.addingTimeInterval(Double(index) * (days * 86400 + 3600))
            data.note = note
            data.startFocus(at: begin)
            _ = data.advance(at: begin.addingTimeInterval(25 * 60))
            data.stop()
        }
        return data
    }

    @Test func tags_mixedText_findsUniqueLowercased() {
        #expect(FocusNote.tags(in: "Proposta #AIFBR e #ação-1 #aifbr # vazio") == ["aifbr", "ação-1"])
    }

    @Test func toggling_tag_addsAndRemoves() {
        #expect(FocusNote.toggling("aifbr", in: "Proposta") == "Proposta #aifbr")
        #expect(FocusNote.toggling("aifbr", in: "Ler #AIFBR hoje #aifbr2") == "Ler hoje #aifbr2")
    }

    @Test func clean_longMultiline_limitsToOneLine() {
        #expect(FocusNote.clean("a\nb") == "a b")
        #expect(FocusNote.clean(String(repeating: "x", count: 500)).count == FocusNote.maxLength)
    }

    @Test func advance_completed_logsNoteAndKeepsIt() {
        let data = completing(["Proposta #aifbr "])
        #expect(data.log.map(\.note) == ["Proposta #aifbr"])
        #expect(data.log.first?.minutes == 25)
        #expect(data.log.first?.startedAt == start)
        #expect(data.note == "Proposta #aifbr ")
    }

    @Test func stop_midSession_logsNothing() {
        var data = FocusData()
        data.startFocus(at: start)
        data.stop()
        #expect(data.log.isEmpty)
    }

    @Test func recentTags_manySessions_newestFirst() {
        #expect(completing(["#a", "#b #c", "#a"]).recentTags(2) == ["a", "b"])
    }

    @Test func tagTotals_week_sumsAndIgnoresOlder() {
        let data = completing(["#antiga", "#b", "#a", "#a #b", "#a"], every: 2)
        let now = data.log.last!.endedAt
        #expect(data.tagTotals(days: 7, until: now) == [TagTotal(tag: "a", minutes: 75), TagTotal(tag: "b", minutes: 50)])
    }

    @Test func duration_minutes_formatsHours() {
        #expect(Texts.duration(25) == "25 min")
        #expect(Texts.duration(60) == "1 h")
        #expect(Texts.duration(135) == "2 h 15 min")
    }
}
