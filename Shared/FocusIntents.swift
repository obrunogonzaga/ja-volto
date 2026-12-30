import AppIntents

@MainActor
enum FocusCommands {
    static var start: () -> Void = {}
    static var stop: () -> Void = {}
}

struct StartFocusIntent: AudioPlaybackIntent {
    static let title: LocalizedStringResource = "Começar sessão de foco"
    static let description = IntentDescription("Começa uma sessão com o tempo escolhido no app e fecha os apps escolhidos.")

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusCommands.start()
        return .result()
    }
}

struct StopFocusIntent: AudioPlaybackIntent {
    static let title: LocalizedStringResource = "Encerrar sessão ou pausa"
    static let description = IntentDescription("Encerra a sessão ou a pausa atual e reabre os apps.")

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusCommands.stop()
        return .result()
    }
}
