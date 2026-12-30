import SwiftUI

struct MenuBarLabel: View {
    let controller: FocusController

    var body: some View {
        switch controller.data.phase {
        case .idle:
            icon(minutes: FocusData.sessionMinutes)
        case .focus:
            icon(minutes: controller.minutesLeft)
            Text("\(controller.minutesLeft) min")
        case .rest:
            Image(systemName: "cup.and.saucer.fill")
            Text("\(controller.minutesLeft) min")
        }
    }

    private func icon(minutes: Int) -> some View {
        Image(nsImage: MenuBarIcon.make(minutes: Double(minutes))).accessibilityLabel("Já Volto")
    }
}

enum MenuBarIcon {
    static func make(minutes: Double) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { rect in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.setLineWidth(1.5)
            context.strokeEllipse(in: rect.insetBy(dx: 1.5, dy: 1.5))
            context.addPath(Wedge(minutes: minutes).path(in: rect.insetBy(dx: 4, dy: 4)).cgPath)
            context.fillPath()
            return true
        }
        image.isTemplate = true
        return image
    }
}

struct MenuPanel: View {
    let controller: FocusController

    var body: some View {
        VStack(spacing: 0) {
            TimerFace(controller: controller, dialSize: 170)
                .padding(18)
                .frame(maxWidth: .infinity)
                .background(Palette.band(controller.data.phase))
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
