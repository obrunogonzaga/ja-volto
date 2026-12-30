import SwiftUI

struct MainView: View {
    @Bindable var controller: FocusController

    var body: some View {
        HStack(spacing: 0) {
            TimerFace(controller: controller, dialSize: 300)
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.band(controller.data.phase))
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    NoticeView(controller: controller)
                    LogSection(controller: controller)
                    AppsSection(controller: controller)
                    PreferencesSection(controller: controller)
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 40)
            }
            .frame(maxWidth: .infinity)
            .background(.background)
        }
        .ignoresSafeArea()
        .animation(.easeInOut(duration: 0.3), value: controller.data.phase)
        .sheet(isPresented: $controller.isAskingConsent) { ConsentSheet(controller: controller) }
    }
}

struct LogSection: View {
    let controller: FocusController

    private var data: FocusData { controller.data }
    private var weekCount: Int { data.recentDays(7, until: controller.now).map(\.sessions).reduce(0, +) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Texts.today(data.sessions(on: controller.now))).font(.system(.largeTitle, design: .rounded, weight: .bold))
            Text(summary).foregroundStyle(.secondary)
            BarsView(days: data.recentDays(14, until: controller.now)).frame(height: 130).padding(.top, 10)
            if !data.sessionsByDay.isEmpty { history }
        }
    }

    private var summary: String {
        guard weekCount > 0 else { return "Cada 25 minutos concluídos contam aqui." }
        return "\(weekCount) nos últimos 7 dias, \(Texts.minutes(weekCount * FocusData.sessionMinutes)) de foco."
    }

    private var history: some View {
        DisclosureGroup("Todos os dias") {
            ForEach(data.sessionsByDay.sorted { $0.key > $1.key }, id: \.key) { day, count in
                LabeledContent(label(for: day), value: Texts.sessions(count)).padding(.vertical, 2)
            }
        }
        .padding(.top, 8)
    }

    private func label(for day: String) -> String {
        guard let date = Self.parser.date(from: day) else { return day }
        return date.formatted(.dateTime.weekday().day().month().year().locale(Texts.locale))
    }

    private static let parser: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}

struct ConsentSheet: View {
    let controller: FocusController

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Posso fechar estes apps?").font(.title2.bold())
            Text("O Já Volto encerra estes apps quando uma sessão começa e, no fim, reabre os que estavam abertos. Um app com algo não salvo ainda pode perguntar antes.")
                .fixedSize(horizontal: false, vertical: true)
            ForEach(controller.data.blockedApps) { AppRow(app: $0) }
            Text("Esta pergunta só aparece uma vez. Depois, as sessões começam direto.").font(.callout).foregroundStyle(.secondary)
            HStack {
                Button("Agora não", role: .cancel) { controller.isAskingConsent = false }.keyboardShortcut(.cancelAction)
                Spacer()
                Button("OK, fechar e começar", action: controller.approveAndStart).keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 420)
    }
}
