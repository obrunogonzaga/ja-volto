import SwiftUI

struct TimerFace: View {
    let controller: FocusController
    let signWidth: CGFloat

    private var data: FocusData { controller.data }

    var body: some View {
        VStack(spacing: signWidth * 0.05) {
            FlippingSign(sign: Sign(data)).frame(width: signWidth)
            Text(Texts.clock(controller.secondsLeft))
                .font(.system(size: signWidth * 0.2, weight: .semibold, design: .rounded))
                .monospacedDigit()
            Text(status).font(.callout).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            buttons.padding(.top, 4)
        }
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
    }

    private var status: String {
        switch data.phase {
        case .idle: "⌥⇧F vira a placa e começa a sessão."
        case .focus: Texts.returning(data.appsToReopen, at: data.endsAt ?? controller.now)
        case .rest: "Descanse os olhos um pouco."
        }
    }

    @ViewBuilder private var buttons: some View {
        HStack(spacing: 8) {
            if data.phase == .focus {
                Button("Encerrar antes", action: controller.stop).buttonStyle(DoorButton(isMain: false))
            } else {
                Button("Começar foco", action: controller.start).buttonStyle(DoorButton(isMain: true))
            }
            if data.phase == .rest {
                Button("Pular pausa", action: controller.stop).buttonStyle(DoorButton(isMain: false))
            }
        }
    }
}

struct DoorView: View {
    let inset: CGFloat

    var body: some View {
        ZStack {
            Palette.door
            Rectangle().strokeBorder(Palette.doorLight, lineWidth: 2).padding(inset).offset(x: 2, y: 2)
            Rectangle().strokeBorder(Palette.doorShade, lineWidth: 2).padding(inset)
        }
    }
}

struct DoorButton: ButtonStyle {
    let isMain: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .lineLimit(1)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .foregroundStyle(isMain ? Palette.navy : .white)
            .background(RoundedRectangle(cornerRadius: 6).fill(isMain ? Palette.yellow : Palette.doorShade))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct NoticeView: View {
    let controller: FocusController

    var body: some View {
        if let notice = controller.notice {
            VStack(alignment: .leading, spacing: 8) {
                Text(notice).fixedSize(horizontal: false, vertical: true)
                HStack {
                    if !controller.data.appsToReopen.isEmpty, controller.data.phase != .focus {
                        Button("Reabrir apps") {
                            controller.notice = nil
                            controller.reopenApps()
                        }
                    }
                    Button("Fechar aviso") { controller.notice = nil }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 6).fill(Palette.yellow.opacity(0.22)))
        }
    }
}
