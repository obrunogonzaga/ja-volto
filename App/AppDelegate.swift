import AppKit
import Carbon.HIToolbox
import WidgetKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let controller: FocusController
    private let notifier = Notifier()
    private var hotKey: HotKey?
    private var ticker: Ticker?
    private lazy var window = MainWindow(controller: controller)
    private lazy var floatingSign = FloatingSign(controller: controller)

    override init() {
        controller = FocusController(store: .appGroup, closer: AppCloser(), notifier: notifier)
        super.init()
        FocusCommands.start = { [controller] in controller.start() }
        FocusCommands.stop = { [controller] in controller.stop() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        connectController()
        notifier.activate(onStart: FocusCommands.start, onSkipBreak: FocusCommands.stop)
        hotKey = HotKey(keyCode: kVK_ANSI_F, modifiers: optionKey | shiftKey, action: FocusCommands.start)
        if hotKey == nil { controller.notice = "O atalho ⌥⇧F já está em uso. Comece as sessões pela barra de menus." }
        ticker?.update(isRunning: controller.data.phase != .idle)
        controller.resume()
        floatingSign.update()
        if !controller.data.hasApprovedClosing { window.show() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        window.show()
        return false
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard !isLoggingOut, controller.data.phase == .focus else { return .terminateNow }
        controller.stop()
        Task {
            await controller.waitForApps()
            sender.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    private var isLoggingOut: Bool {
        NSAppleEventManager.shared().currentAppleEvent?.attributeDescriptor(forKeyword: AEKeyword(kAEQuitReason)) != nil
    }

    private func connectController() {
        ticker = Ticker { [controller] in controller.tick() }
        controller.onShowWindow = { [weak self] in self?.window.show() }
        controller.onChange = { [weak self] in self?.handleChange() }
    }

    private func handleChange() {
        ticker?.update(isRunning: controller.data.phase != .idle)
        floatingSign.update()
        WidgetCenter.shared.reloadAllTimelines()
    }
}
