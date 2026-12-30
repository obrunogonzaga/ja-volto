import SwiftUI

struct MainView: View {
    @Bindable var controller: FocusController

    var body: some View {
        HStack(spacing: 0) {
            TimerFace(controller: controller, signWidth: 270)
                .padding(.horizontal, 60)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(DoorView(inset: 34))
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
        .sheet(isPresented: $controller.isAskingConsent) { ConsentSheet(controller: controller) }
    }
}

struct LogSection: View {
    let controller: FocusController
    @Environment(\.colorScheme) private var colorScheme

    private var data: FocusData { controller.data }
    private var weekCount: Int { data.recentDays(7, until: controller.now).map(\.sessions).reduce(0, +) }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            SignHeading(Texts.today(data.sessions(on: controller.now)), size: 32)
            Text(summary).foregroundStyle(.secondary)
            tallies.padding(.top, 14)
            sessions(on: FocusData.dayKey(controller.now)).padding(.top, 14)
            if !tagTotals.isEmpty { TagTotals(totals: tagTotals).padding(.top, 14) }
            if !data.sessionsByDay.isEmpty { history }
        }
    }

    private var weekMinutes: Int { data.recentDays(7, until: controller.now).map { data.focusedMinutes(on: $0.day) }.reduce(0, +) }
    private var todayInk: Color { colorScheme == .dark ? Palette.yellow : Palette.red }

    private var tallies: some View {
        let days = data.recentDays(14, until: controller.now)
        return VStack(spacing: 14) {
            TallyWeek(days: Array(days.prefix(7)), ink: .secondary, todayInk: todayInk)
            TallyWeek(days: Array(days.suffix(7)), today: days.last?.day, ink: .primary, todayInk: todayInk)
        }
    }

    private var summary: String {
        guard weekCount > 0 else { return "Cada sessão concluída conta aqui." }
        return "\(weekCount) nos últimos 7 dias, \(Texts.duration(weekMinutes)) de foco."
    }

    private var tagTotals: [TagTotal] { data.tagTotals(days: 7, until: controller.now) }

    private func sessions(on day: String) -> some View {
        VStack(spacing: 4) {
            ForEach(data.log(onDay: day)) { session in
                SessionRow(session: session) { controller.editNote(of: session.id, to: $0) }
            }
        }
    }

    private var history: some View {
        DisclosureGroup("Todos os dias") {
            ForEach(data.sessionsByDay.sorted { $0.key > $1.key }, id: \.key) { day, count in
                LabeledContent(label(for: day), value: Texts.sessions(count)).fontWeight(.medium).padding(.top, 6)
                sessions(on: day)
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
