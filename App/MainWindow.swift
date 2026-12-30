import SwiftUI

@MainActor
final class MainWindow {
    private let window: NSWindow

    init(controller: FocusController) {
        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 860, height: 620),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: true
        )
        window.title = "Já Volto"
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.isReleasedWhenClosed = false
        window.contentMinSize = NSSize(width: 720, height: 540)
        window.contentView = NSHostingView(rootView: MainView(controller: controller))
        window.center()
        window.setFrameAutosaveName("principal")
    }

    func show() {
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }
}
