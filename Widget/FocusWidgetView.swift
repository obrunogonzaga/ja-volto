import SwiftUI
import WidgetKit

struct FocusWidgetView: View {
    let entry: FocusEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode

    private var phase: Phase { entry.data.phase }
    private var sessionsToday: Int { entry.data.sessions(on: entry.date) }

    var body: some View {
        content
            .foregroundStyle(.white)
            .containerBackground(Palette.door, for: .widget)
    }

    @ViewBuilder private var content: some View {
        switch family {
        case .systemSmall: small
        case .systemLarge: large
        default: medium
        }
    }

    private var small: some View {
        VStack(spacing: 8) {
            sign
            HStack {
                countdown(size: 26)
                Spacer(minLength: 4)
                actionButton.labelStyle(.iconOnly)
            }
        }
    }

    private var medium: some View {
        HStack(spacing: 18) {
            sign
            VStack(alignment: .leading, spacing: 4) {
                countdown(size: 40)
                Text(Texts.today(sessionsToday)).font(.subheadline)
                Spacer(minLength: 4)
                actionButton
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var large: some View {
        VStack(spacing: 16) {
            sign
            HStack {
                countdown(size: 40)
                Spacer(minLength: 8)
                actionButton
            }
            week
        }
    }

    private var isFullColor: Bool { renderingMode == .fullColor }

    private var sign: some View { SignView(sign: Sign(entry.data), isMonochrome: !isFullColor) }

    private var week: some View {
        let days = entry.data.recentDays(7, until: entry.date)
        return TallyWeek(days: days, today: days.last?.day, ink: .white, todayInk: isFullColor ? Palette.yellow : .white)
    }

    @ViewBuilder private func countdown(size: CGFloat) -> some View {
        Group {
            if let end = entry.data.endsAt, end > entry.date {
                Text(timerInterval: entry.date...end, countsDown: true, showsHours: false)
            } else {
                Text(Texts.clock(entry.data.secondsLeft(at: entry.date)))
            }
        }
        .font(.system(size: size, weight: .semibold, design: .rounded))
        .monospacedDigit()
        .minimumScaleFactor(0.7)
        .lineLimit(1)
    }

    @ViewBuilder private var actionButton: some View {
        if phase == .focus {
            Button(intent: StopFocusIntent()) { Label("Encerrar", systemImage: "stop.fill") }.buttonStyle(WidgetButton())
        } else {
            Button(intent: StartFocusIntent()) { Label("Começar", systemImage: "play.fill") }.buttonStyle(WidgetButton())
        }
    }
}

struct WidgetButton: ButtonStyle {
    @Environment(\.widgetRenderingMode) private var renderingMode

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .foregroundStyle(renderingMode == .fullColor ? Palette.navy : .white)
            .background(RoundedRectangle(cornerRadius: 6).fill(renderingMode == .fullColor ? Palette.yellow : .white.opacity(0.2)))
    }
}
