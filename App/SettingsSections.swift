import ServiceManagement
import SwiftUI

struct AppRow: View {
    let app: BlockedApp

    var body: some View {
        HStack(spacing: 10) {
            Image(nsImage: InstalledApps.icon(for: app.id)).resizable().frame(width: 26, height: 26)
            Text(app.name)
        }
    }
}

struct AppsSection: View {
    let controller: FocusController
    @State private var isPicking = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SignHeading("Fechados durante o foco", size: 21)
            if controller.data.blockedApps.isEmpty {
                Text("Nada será fechado. O timer só conta o tempo.").foregroundStyle(.secondary)
            }
            ForEach(controller.data.blockedApps) { app in
                HStack {
                    AppRow(app: app)
                    Spacer()
                    Button("Remover") { controller.remove(app) }.accessibilityLabel("Remover \(app.name)")
                }
            }
            Button("Adicionar app…") { isPicking = true }
                .popover(isPresented: $isPicking) { AppPicker(controller: controller) }
        }
    }
}

struct AppPicker: View {
    let controller: FocusController
    @State private var apps: [InstalledApp] = []
    @State private var query = ""

    private var matches: [InstalledApp] {
        apps.filter { app in
            !controller.data.blockedApps.contains { $0.id == app.id } && (query.isEmpty || app.name.localizedStandardContains(query))
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            TextField("Buscar apps", text: $query).textFieldStyle(.roundedBorder)
            List(matches) { app in
                HStack {
                    AppRow(app: app.blocked)
                    Spacer()
                    Button("Adicionar") { controller.add(app.blocked) }.accessibilityLabel("Adicionar \(app.name)")
                }
            }
        }
        .padding(12)
        .frame(width: 340, height: 380)
        .task { apps = await InstalledApps.load() }
    }
}

struct PreferencesSection: View {
    let controller: FocusController
    @Environment(\.openURL) private var openURL
    @State private var opensAtLogin = SMAppService.mainApp.status == .enabled
    @State private var areNotificationsDenied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SignHeading("Ajustes", size: 21)
            Picker("Duração da pausa", selection: breakMinutes) {
                ForEach([5, 10, 15], id: \.self) { Text(Texts.minutes($0)).tag($0) }
            }
            .fixedSize()
            Toggle("Mostrar plaquinha flutuante durante a sessão", isOn: floatingSign)
            Toggle("Abrir ao iniciar o Mac", isOn: $opensAtLogin).onChange(of: opensAtLogin, updateLoginItem)
            if areNotificationsDenied { notificationsWarning }
        }
        .task(id: controller.data.phase) { areNotificationsDenied = await Notifier.isDenied() }
    }

    private var breakMinutes: Binding<Int> {
        Binding(get: { controller.data.breakMinutes }, set: controller.setBreakMinutes)
    }

    private var floatingSign: Binding<Bool> {
        Binding(get: { controller.data.showsFloatingSign }, set: controller.setFloatingSign)
    }

    private var notificationsWarning: some View {
        HStack {
            Text("As notificações estão desativadas.")
            Button("Abrir Ajustes do Sistema") {
                URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension").map { openURL($0) }
            }
        }
    }

    private func updateLoginItem() {
        let isEnabled = SMAppService.mainApp.status == .enabled
        guard opensAtLogin != isEnabled else { return }
        do {
            try opensAtLogin ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
        } catch {
            controller.notice = "Não consegui mudar a abertura automática: \(error.localizedDescription)"
            opensAtLogin = isEnabled
        }
    }
}
