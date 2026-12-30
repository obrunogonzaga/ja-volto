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
            .containerBackground(Palette.band(phase), for: .widget)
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
            dial(showsNumbers: false)
            HStack {
                countdown(size: 26)
                Spacer(minLength: 4)
                actionButton.labelStyle(.iconOnly)
            }
        }
    }

    private var medium: some View {
        HStack(spacing: 18) {
            dial(showsNumbers: true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline.weight(.medium))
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
            medium.frame(maxHeight: 150)
            BarsView(days: entry.data.recentDays(7, until: entry.date), todayColor: .white, barColor: .white.opacity(0.5))
        }
    }

    private var title: String {
        switch phase {
        case .idle: "Pronto para focar"
        case .focus: "Em foco"
        case .rest: "Pausa"
        }
    }

    private func dial(showsNumbers: Bool) -> some View {
        DialView(
            minutes: entry.data.secondsLeft(at: entry.date) / 60,
            phase: phase,
            showsNumbers: showsNumbers,
            isMonochrome: renderingMode != .fullColor
        )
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
            Button(intent: StopFocusIntent()) { Label("Encerrar", systemImage: "stop.fill") }.buttonStyle(WidgetButton(phase: phase))
        } else {
            Button(intent: StartFocusIntent()) { Label("Começar", systemImage: "play.fill") }.buttonStyle(WidgetButton(phase: phase))
        }
    }
}

struct WidgetButton: ButtonStyle {
    let phase: Phase
    @Environment(\.widgetRenderingMode) private var renderingMode

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .foregroundStyle(renderingMode == .fullColor ? Palette.band(phase) : .primary)
            .background(Capsule().fill(renderingMode == .fullColor ? Color.white : .primary.opacity(0.2)))
    }
}
