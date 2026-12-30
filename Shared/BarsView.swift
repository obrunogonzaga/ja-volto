import SwiftUI

struct BarsView: View {
    let days: [DayCount]
    var todayColor = Palette.tomato
    var barColor = Color.secondary.opacity(0.45)

    private var peak: Int { max(4, days.map(\.sessions).max() ?? 0) }

    var body: some View {
        HStack(alignment: .bottom, spacing: 5) {
            ForEach(days) { day in
                column(day, isToday: day.id == days.last?.id)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func column(_ day: DayCount, isToday: Bool) -> some View {
        VStack(spacing: 3) {
            GeometryReader { proxy in
                bar(day, height: proxy.size.height, isToday: isToday)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            }
            Text(day.day.formatted(.dateTime.weekday(.narrow).locale(Texts.locale)))
                .font(.caption2.weight(isToday ? .bold : .regular))
                .opacity(isToday ? 1 : 0.75)
        }
        .accessibilityLabel("\(day.day.formatted(.dateTime.day().month().locale(Texts.locale))): \(Texts.sessions(day.sessions))")
    }

    private func bar(_ day: DayCount, height: CGFloat, isToday: Bool) -> some View {
        VStack(spacing: 2) {
            if day.sessions > 0 {
                Text("\(day.sessions)").font(.caption2.weight(.semibold)).monospacedDigit()
            }
            UnevenRoundedRectangle(topLeadingRadius: 3, topTrailingRadius: 3)
                .fill(isToday ? todayColor : barColor)
                .frame(height: max(3, (height - 18) * CGFloat(day.sessions) / CGFloat(peak)))
        }
    }
}
