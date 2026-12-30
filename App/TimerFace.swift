import SwiftUI

struct TimerFace: View {
    let controller: FocusController
    let dialSize: CGFloat

    private var phase: Phase { controller.data.phase }

    var body: some View {
        VStack(spacing: 12) {
            DialView(minutes: controller.secondsLeft / 60, phase: phase)
                .frame(maxWidth: dialSize, maxHeight: dialSize)
            Text(Texts.clock(controller.secondsLeft))
                .font(.system(size: dialSize * 0.27, weight: .semibold, design: .rounded))
                .monospacedDigit()
            Text(status).font(.callout).multilineTextAlignment(.center)
            buttons
        }
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
    }

    private var status: String {
        switch phase {
        case .idle: "Tudo pronto. ⌥⇧F começa de qualquer lugar."
        case .focus: "Em foco. Seus apps voltam no fim."
        case .rest: "Hora da pausa. Descanse os olhos."
        }
    }

    @ViewBuilder private var buttons: some View {
        HStack(spacing: 8) {
            if phase == .focus {
                Button("Encerrar antes", action: controller.stop).buttonStyle(BandButton(isMain: false, phase: phase))
            } else {
                Button("Começar a focar", action: controller.start).buttonStyle(BandButton(isMain: true, phase: phase))
            }
            if phase == .rest {
                Button("Pular pausa", action: controller.stop).buttonStyle(BandButton(isMain: false, phase: phase))
            }
        }
    }
}

struct BandButton: ButtonStyle {
    let isMain: Bool
    let phase: Phase

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .lineLimit(1)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .foregroundStyle(isMain ? Palette.band(phase) : .white)
            .background(Capsule(style: .circular).fill(.white.opacity(isMain ? 1 : 0.2)))
            .contentShape(Capsule())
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
            .background(RoundedRectangle(cornerRadius: 10).fill(Palette.tomato.opacity(0.12)))
        }
    }
}
