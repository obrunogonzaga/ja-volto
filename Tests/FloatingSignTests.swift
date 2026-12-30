import CoreGraphics
import Foundation
import Testing

struct FloatingSignTests {
    private let size = CGSize(width: 160, height: 140)
    private let main = CGRect(x: 0, y: 80, width: 1710, height: 990)
    private let side = CGRect(x: 1710, y: 0, width: 1920, height: 1080)

    @Test func origin_neverMoved_topRightOfMain() {
        #expect(FloatingSpot.origin(saved: nil, size: size, screens: [main, side]) == CGPoint(x: 1550, y: 930))
    }

    @Test func origin_saved_keepsSpotOnAnyScreen() {
        let spot = CGPoint(x: 2000, y: 300)
        #expect(FloatingSpot.origin(saved: spot, size: size, screens: [main, side]) == spot)
    }

    @Test func origin_screenGone_returnsToMain() {
        #expect(FloatingSpot.origin(saved: CGPoint(x: 2000, y: 300), size: size, screens: [main]) == CGPoint(x: 1550, y: 930))
    }

    @Test func origin_partlyOutside_isPulledIn() {
        #expect(FloatingSpot.origin(saved: CGPoint(x: -50, y: 20), size: size, screens: [main]) == CGPoint(x: 0, y: 80))
    }

    @Test func countdown_phases_showMinutesAndReturnTime() {
        var data = FocusData()
        let start = Date(timeIntervalSince1970: 1_798_542_000)
        data.startFocus(at: start)
        let end = Texts.hour(start.addingTimeInterval(25 * 60))
        let focus = Sign(countdown: data, minutes: 17)
        #expect(focus.phase == .focus)
        #expect(focus.title == "17 min")
        #expect(focus.subtitle == "volto às \(end)")
        _ = data.advance(at: start.addingTimeInterval(25 * 60))
        #expect(Sign(countdown: data, minutes: 5).subtitle.hasPrefix("café até "))
    }

    @Test func decode_oldFile_showsFloatingSign() throws {
        #expect(try JSONDecoder().decode(FocusData.self, from: Data("{}".utf8)).showsFloatingSign)
    }
}
