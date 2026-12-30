import SwiftUI

struct MenuBarLabel: View {
    let controller: FocusController

    private var phase: Phase { controller.data.phase }

    var body: some View {
        Image(nsImage: MenuBarIcon.make(phase: phase, minutes: controller.minutesLeft)).accessibilityLabel(label)
    }

    private var label: String {
        switch phase {
        case .idle: "Já Volto"
        case .focus: "Já Volto, foco, \(Texts.minutes(controller.minutesLeft))"
        case .rest: "Já Volto, pausa, \(Texts.minutes(controller.minutesLeft))"
        }
    }
}

enum MenuBarIcon {
    private static let size = NSSize(width: 26, height: 20)
    private static let board = NSRect(x: 1, y: 6, width: 24, height: 13.5)

    static func make(phase: Phase, minutes: Int) -> NSImage {
        let image = NSImage(size: size, flipped: true) { _ in
            drawString()
            drawBoard(isFilled: phase == .focus)
            if phase != .idle { drawMinutes(minutes, isCutOut: phase == .focus) }
            return true
        }
        image.isTemplate = true
        return image
    }

    private static func drawString() {
        let path = NSBezierPath()
        path.move(to: NSPoint(x: 6, y: board.minY))
        path.line(to: NSPoint(x: 13, y: 1.5))
        path.line(to: NSPoint(x: 20, y: board.minY))
        path.lineWidth = 1.3
        path.lineJoinStyle = .round
        path.stroke()
    }

    private static func drawBoard(isFilled: Bool) {
        let path = NSBezierPath(roundedRect: isFilled ? board : board.insetBy(dx: 0.7, dy: 0.7), xRadius: 2, yRadius: 2)
        path.lineWidth = 1.4
        isFilled ? path.fill() : path.stroke()
    }

    private static func drawMinutes(_ minutes: Int, isCutOut: Bool) {
        let font = NSFont.monospacedDigitSystemFont(ofSize: 11.5, weight: .bold)
        let text = NSAttributedString(string: "\(minutes)", attributes: [.font: font, .foregroundColor: NSColor.black])
        let baseline = board.midY - font.capHeight / 2
        let origin = NSPoint(x: board.midX - text.size().width / 2, y: baseline - (font.ascender - font.capHeight))
        NSGraphicsContext.current?.compositingOperation = isCutOut ? .destinationOut : .sourceOver
        text.draw(at: origin)
    }
}

struct MenuPanel: View {
    let controller: FocusController

    var body: some View {
        VStack(spacing: 0) {
            TimerFace(controller: controller, signWidth: 200)
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 30)
                .frame(maxWidth: .infinity)
                .background(DoorView(inset: 12))
            footer
        }
        .frame(width: 280)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 10) {
            NoticeView(controller: controller)
            Text(Texts.today(controller.data.sessions(on: controller.now))).font(.headline)
            HStack {
                Button("Abrir janela") { controller.onShowWindow() }
                Spacer()
                Button("Sair") { NSApp.terminate(nil) }
            }
        }
        .padding(14)
    }
}
