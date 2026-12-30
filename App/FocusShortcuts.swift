import AppIntents

struct FocusShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartFocusIntent(),
            phrases: ["Começar uma sessão no \(.applicationName)", "Iniciar \(.applicationName)"],
            shortTitle: "Começar foco",
            systemImageName: "timer"
        )
        AppShortcut(
            intent: StopFocusIntent(),
            phrases: ["Encerrar a sessão no \(.applicationName)", "Parar \(.applicationName)"],
            shortTitle: "Encerrar foco",
            systemImageName: "stop.fill"
        )
    }
}
