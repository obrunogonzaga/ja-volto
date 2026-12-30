import SwiftUI

enum Tally {
    static let groupSize = 5
    static let maxGroups = 4

    static func groups(_ count: Int) -> [Int] {
        stride(from: 0, to: count, by: groupSize).map { min(groupSize, count - $0) }
    }
}

struct TallyWeek: View {
    let days: [DayCount]
    var today: Date?
    let ink: Color
    let todayInk: Color

    private var height: CGFloat { days.contains { Tally.groups($0.sessions).count > 2 } ? 44 : 22 }

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(days) { TallyDay(day: $0, height: height, isToday: $0.day == today, ink: $0.day == today ? todayInk : ink) }
        }
    }
}

private struct TallyDay: View {
    let day: DayCount
    let height: CGFloat
    let isToday: Bool
    let ink: Color

    var body: some View {
        VStack(spacing: 4) {
            marks.frame(maxWidth: .infinity, minHeight: height, alignment: .bottom)
            Text(label).font(.caption2.weight(isToday ? .bold : .regular)).foregroundStyle(ink).opacity(isToday ? 1 : 0.8)
        }
        .accessibilityElement()
        .accessibilityLabel("\(day.day.formatted(.dateTime.day().month().locale(Texts.locale))): \(Texts.sessions(day.sessions))")
    }

    private var groups: [Int] { Tally.groups(day.sessions) }

    @ViewBuilder private var marks: some View {
        if groups.isEmpty {
            Circle().fill(ink.opacity(0.4)).frame(width: 3, height: 3).padding(.bottom, 2)
        } else if groups.count > Tally.maxGroups {
            SignText("\(day.sessions)", size: 24).foregroundStyle(ink)
        } else {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(groups.indices, id: \.self) { TallyGroup(count: groups[$0]).stroke(ink, style: brush).frame(width: 20, height: 20) }
            }
        }
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.fixed(20), spacing: 3), count: min(2, groups.count))
    }

    private var brush: StrokeStyle { StrokeStyle(lineWidth: 2.2, lineCap: .round) }

    private var label: String {
        isToday ? "hoje" : day.day.formatted(.dateTime.weekday(.abbreviated).locale(Texts.locale)).replacing(".", with: "")
    }
}

private struct TallyGroup: Shape {
    let count: Int

    private static let wobble: [CGFloat] = [0.6, -0.8, 0.3, -0.4]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let strokes = min(count, 4)
        let gap = rect.width / 4.4
        let first = rect.midX - gap * CGFloat(strokes - 1) / 2
        for index in 0..<strokes {
            let x = first + gap * CGFloat(index)
            path.move(to: CGPoint(x: x + Self.wobble[index], y: rect.minY + 1))
            path.addLine(to: CGPoint(x: x - Self.wobble[index], y: rect.maxY - 1))
        }
        guard count == Tally.groupSize else { return path }
        path.move(to: CGPoint(x: rect.minX - 1, y: rect.maxY - 5))
        path.addLine(to: CGPoint(x: rect.maxX + 1, y: rect.minY + 5))
        return path
    }
}
