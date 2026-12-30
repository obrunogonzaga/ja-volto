import SwiftUI

struct MiniSign: View {
    static let signWidth: CGFloat = 132
    static let swingRoom: CGFloat = 14
    static let size = CGSize(
        width: signWidth + swingRoom * 2,
        height: signWidth * SignLayout.size.height / SignLayout.size.width + swingRoom * 2
    )

    let controller: FocusController

    var body: some View {
        FlippingSign(sign: Sign(countdown: controller.data, minutes: controller.minutesLeft))
            .frame(width: Self.signWidth)
            .padding(Self.swingRoom)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Abre a janela do Já Volto")
            .accessibilityAction { controller.onShowWindow() }
    }
}

@MainActor
final class FloatingSign {
    private static let spotKey = "plaquinha"
    private let controller: FocusController
    private lazy var panel = makePanel()

    init(controller: FocusController) {
        self.controller = controller
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.place() }
        }
    }

    func update() {
        guard controller.data.showsFloatingSign, controller.data.phase != .idle else { return panel.orderOut(nil) }
        guard !panel.isVisible else { return }
        place()
        panel.orderFrontRegardless()
    }

    private func place() {
        let saved = UserDefaults.standard.string(forKey: Self.spotKey).map(NSPointFromString)
        panel.setFrameOrigin(FloatingSpot.origin(saved: saved, size: MiniSign.size, screens: NSScreen.screens.map(\.visibleFrame)))
    }

    private func saveSpot() {
        UserDefaults.standard.set(NSStringFromPoint(panel.frame.origin), forKey: Self.spotKey)
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(contentRect: NSRect(origin: .zero, size: MiniSign.size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.title = "Já Volto, plaquinha"
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        let view = DraggableView(rootView: MiniSign(controller: controller))
        view.sizingOptions = []
        view.onClick = { [controller] in controller.onShowWindow() }
        view.onMove = { [weak self] in self?.saveSpot() }
        panel.contentView = view
        return panel
    }
}

private final class DraggableView<Content: View>: NSHostingView<Content> {
    private let dragThreshold: CGFloat = 3
    private var grab: (mouse: NSPoint, origin: NSPoint)?
    private var isDragging = false
    var onClick: () -> Void = {}
    var onMove: () -> Void = {}

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func hitTest(_ point: NSPoint) -> NSView? { frame.contains(point) ? self : nil }

    override func mouseDown(with event: NSEvent) {
        grab = window.map { (NSEvent.mouseLocation, $0.frame.origin) }
        isDragging = false
    }

    override func mouseDragged(with event: NSEvent) {
        guard let grab else { return }
        let mouse = NSEvent.mouseLocation
        let shift = CGVector(dx: mouse.x - grab.mouse.x, dy: mouse.y - grab.mouse.y)
        isDragging = isDragging || hypot(shift.dx, shift.dy) > dragThreshold
        guard isDragging else { return }
        window?.setFrameOrigin(NSPoint(x: grab.origin.x + shift.dx, y: grab.origin.y + shift.dy))
    }

    override func mouseUp(with event: NSEvent) {
        guard grab != nil else { return }
        grab = nil
        isDragging ? onMove() : onClick()
    }
}
