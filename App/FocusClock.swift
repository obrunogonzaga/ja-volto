import SwiftUI

struct FocusClock: View {
    let controller: FocusController
    let plateHeight: CGFloat

    private var minutes: Int { controller.data.focusMinutes }
    private var isChoosing: Bool { controller.data.phase == .idle }

    var body: some View {
        HStack(spacing: plateHeight * 0.2) {
            if isChoosing { step(-FocusData.focusStep, icon: "minus", label: "Diminuir o tempo de foco") }
            PlateClock(seconds: controller.secondsLeft, plateHeight: plateHeight)
            if isChoosing { step(FocusData.focusStep, icon: "plus", label: "Aumentar o tempo de foco") }
        }
    }

    private func step(_ change: Int, icon: String, label: String) -> some View {
        Button { controller.setFocusMinutes(minutes + change) } label: {
            Image(systemName: icon).font(.system(size: 13, weight: .bold)).frame(width: 28, height: 28)
        }
        .buttonStyle(StepButton())
        .buttonRepeatBehavior(.enabled)
        .disabled(!FocusData.focusRange.contains(minutes + change))
        .accessibilityLabel(label)
        .accessibilityValue(Texts.minutes(minutes))
        .help(label)
    }
}

private struct StepButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .background(Circle().fill(Palette.doorShade))
            .contentShape(Circle())
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.35)
    }
}
