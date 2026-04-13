import AppIntents

struct StartFocusBoySession: AppIntent {
    static var title: LocalizedStringResource = "Start FocusBoy Session"
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusManager.shared.startSession()
        return .result()
    }
}

struct IsSessionActiveIntent: AppIntent {
    static var title: LocalizedStringResource = "Is FocusBoy Session Active?"
    
    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<Bool> {
        // Now accounts for both manual timers and scheduled windows
        return .result(value: FocusManager.shared.isEffectiveSessionActive)
    }
}

struct LogCheatingAttempt: AppIntent {
    static var title: LocalizedStringResource = "Log Instagram Attempt"
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        FocusManager.shared.logAttempt()
        return .result()
    }
}

struct FocusBoyShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartFocusBoySession(),
            phrases: ["Start a focus session in \(.applicationName)"],
            shortTitle: "Start FocusBoy",
            systemImageName: "timer"
        )
    }
}
