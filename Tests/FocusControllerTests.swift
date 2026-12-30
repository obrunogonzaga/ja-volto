import Foundation
import Observation
import Testing

@MainActor
private final class FakeCloser: AppClosing {
    var openIDs: Set<String>
    var stuckIDs: Set<String> = []
    var failingIDs: Set<String> = []

    init(open: [String]) { openIDs = Set(open) }

    func running(among apps: [BlockedApp]) -> [BlockedApp] { apps.filter { openIDs.contains($0.id) } }

    func close(_ apps: [BlockedApp]) async -> [BlockedApp] {
        openIDs.subtract(apps.map(\.id).filter { !stuckIDs.contains($0) })
        return running(among: apps)
    }

    func open(_ apps: [BlockedApp]) async -> [BlockedApp] {
        openIDs.formUnion(apps.map(\.id).filter { !failingIDs.contains($0) })
        return apps.filter { failingIDs.contains($0.id) }
    }
}

@MainActor
private final class FakeNotifier: Notifying {
    var messages: [String] = []
    func prepare() {}
    func focusCompleted(sessionsToday: Int, breakMinutes: Int) { messages.append("focus \(sessionsToday) \(breakMinutes)") }
    func breakCompleted() { messages.append("break") }
}

@MainActor
struct FocusControllerTests {
    private final class Clock { var now = Date(timeIntervalSince1970: 1_798_542_000) }

    private let clock = Clock()
    private let closer = FakeCloser(open: ["com.apple.mail"])
    private let notifier = FakeNotifier()
    private let store = SharedStore(fileURL: .temporaryDirectory.appending(path: "\(UUID().uuidString)/foco.json"))

    private func makeController() -> FocusController {
        FocusController(store: store, closer: closer, notifier: notifier, clock: { [clock] in clock.now })
    }

    private func pass(minutes: Double, _ controller: FocusController) async {
        clock.now += minutes * 60
        controller.tick()
        await controller.waitForApps()
    }

    @Test func setFocusMinutes_choices_clampsAndPersists() {
        let controller = makeController()
        controller.setFocusMinutes(45)
        #expect(controller.secondsLeft == 2700)
        #expect(controller.minutesLeft == 45)
        #expect(store.load().focusMinutes == 45)
        controller.setFocusMinutes(0)
        #expect(controller.data.focusMinutes == 5)
    }

    @Test func tick_sameMinute_keepsObserversQuiet() {
        let controller = makeController()
        controller.approveAndStart()
        nonisolated(unsafe) var changes = 0
        withObservationTracking { _ = (controller.data, controller.minutesLeft) } onChange: { changes += 1 }
        controller.tick()
        #expect(changes == 0)
        controller.setFloatingSign(false)
        #expect(changes == 1)
        #expect(!store.load().showsFloatingSign)
    }

    @Test func notes_edits_persistWithoutReloading() async {
        let controller = makeController()
        var reloads = 0
        controller.setNote("Proposta #aifbr")
        controller.approveAndStart()
        await pass(minutes: 25, controller)
        controller.onChange = { reloads += 1 }
        controller.editNote(of: controller.data.log[0].id, to: "Contrato #aifbr")
        controller.setNote("Outra")
        #expect(reloads == 0)
        #expect(store.load().log.map(\.note) == ["Contrato #aifbr"])
        #expect(store.load().note == "Outra")
    }

    @Test func start_firstTime_asksBeforeClosing() async {
        let controller = makeController()
        controller.start()
        await controller.waitForApps()
        #expect(controller.isAskingConsent)
        #expect(controller.data.phase == .idle)
        #expect(closer.openIDs == ["com.apple.mail"])
    }

    @Test func start_afterApproval_doesNotAskAgain() async {
        let controller = makeController()
        controller.approveAndStart()
        controller.stop()
        let relaunched = makeController()
        relaunched.start()
        #expect(!relaunched.isAskingConsent)
        #expect(relaunched.data.phase == .focus)
    }

    @Test func approveAndStart_openApps_closesThenReopensOnlyThose() async {
        let controller = makeController()
        controller.approveAndStart()
        await controller.waitForApps()
        #expect(closer.openIDs.isEmpty)
        await pass(minutes: 25, controller)
        #expect(closer.openIDs == ["com.apple.mail"])
        #expect(notifier.messages == ["focus 1 5"])
    }

    @Test func tick_breakEnds_notifies() async {
        let controller = makeController()
        controller.approveAndStart()
        await pass(minutes: 25, controller)
        await pass(minutes: 5, controller)
        #expect(notifier.messages == ["focus 1 5", "break"])
    }

    @Test func stop_midSession_reopensWithoutCounting() async {
        let controller = makeController()
        controller.approveAndStart()
        await controller.waitForApps()
        controller.stop()
        await controller.waitForApps()
        #expect(closer.openIDs == ["com.apple.mail"])
        #expect(controller.data.sessionsByDay.isEmpty)
    }

    @Test func resume_afterCrash_reopensApps() async {
        let controller = makeController()
        controller.approveAndStart()
        await controller.waitForApps()
        clock.now += 3 * 3600
        let relaunched = makeController()
        relaunched.resume()
        await relaunched.waitForApps()
        #expect(closer.openIDs == ["com.apple.mail"])
        #expect(relaunched.notice != nil)
    }

    @Test func closeApps_unsavedWork_warnsAndLeavesOpen() async {
        closer.stuckIDs = ["com.apple.mail"]
        let controller = makeController()
        controller.approveAndStart()
        await controller.waitForApps()
        #expect(closer.openIDs == ["com.apple.mail"])
        #expect(controller.notice?.contains("Mail") == true)
    }

    @Test func reopenApps_failure_keepsForRetry() async {
        closer.failingIDs = ["com.apple.mail"]
        let controller = makeController()
        controller.approveAndStart()
        await controller.waitForApps()
        controller.stop()
        await controller.waitForApps()
        #expect(controller.data.appsToReopen.map(\.id) == ["com.apple.mail"])
        closer.failingIDs = []
        controller.reopenApps()
        await controller.waitForApps()
        #expect(controller.data.appsToReopen.isEmpty)
    }

    @Test func settings_changes_persist() {
        let controller = makeController()
        let chess = BlockedApp(id: "com.apple.Chess", name: "Chess")
        controller.add(chess)
        controller.add(chess)
        controller.remove(BlockedApp.defaults[0])
        controller.setBreakMinutes(10)
        #expect(store.load().blockedApps.map(\.name) == ["Mail", "Mensagens", "Chess"])
        #expect(store.load().breakMinutes == 10)
    }

    @Test func init_unreadableFile_keepsBackup() throws {
        try store.save(FocusData())
        try Data("quebrado".utf8).write(to: store.fileURL)
        _ = makeController()
        let files = try FileManager.default.contentsOfDirectory(atPath: store.fileURL.deletingLastPathComponent().path)
        #expect(files.contains { $0.hasSuffix(".bak") })
    }
}
