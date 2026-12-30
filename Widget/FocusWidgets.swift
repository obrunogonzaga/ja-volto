import SwiftUI
import WidgetKit

@main
struct FocusWidgets: WidgetBundle {
    var body: some Widget {
        FocusWidget()
        StartFocusControl()
    }
}

struct FocusEntry: TimelineEntry {
    let date: Date
    let data: FocusData
}

struct FocusProvider: TimelineProvider {
    func placeholder(in context: Context) -> FocusEntry {
        FocusEntry(date: .now, data: FocusData())
    }

    func getSnapshot(in context: Context, completion: @escaping (FocusEntry) -> Void) {
        completion(FocusEntry(date: .now, data: SharedStore.appGroup.load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FocusEntry>) -> Void) {
        let states = SharedStore.appGroup.load().upcomingStates(from: .now)
        completion(Timeline(entries: states.map { FocusEntry(date: $0.date, data: $0.data) }, policy: .after(nextRefresh(after: states))))
    }

    private func nextRefresh(after states: [(date: Date, data: FocusData)]) -> Date {
        let last = states.last?.date ?? .now
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: last))
        return tomorrow ?? last.addingTimeInterval(3600)
    }
}

struct FocusWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "FocusWidget", provider: FocusProvider()) { entry in
            FocusWidgetView(entry: entry)
        }
        .configurationDisplayName("Já Volto")
        .description("Veja o tempo restante e comece uma sessão.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

struct StartFocusControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "StartFocusControl") {
            ControlWidgetButton(action: StartFocusIntent()) {
                Label("Começar foco", systemImage: "timer")
            }
        }
        .displayName("Começar foco")
        .description("Começa uma sessão com o tempo escolhido no app.")
    }
}
