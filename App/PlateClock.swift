import SwiftUI

struct PlateClock: View {
    let seconds: TimeInterval
    let plateHeight: CGFloat
    @State private var isVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var characters: [Character] { Array(Texts.clock(seconds)) }

    var body: some View {
        HStack(spacing: plateHeight * 0.09) {
            ForEach(characters.indices, id: \.self) { index in
                if characters[index].isNumber {
                    NumberPlate(digit: characters[index], height: plateHeight, tilt: tilt(index), isCalm: index == characters.count - 1, isAnimated: isVisible && !reduceMotion)
                } else {
                    colon
                }
            }
        }
        .background(WindowVisibility(isVisible: $isVisible))
        .accessibilityElement()
        .accessibilityLabel(Texts.clock(seconds))
    }

    private var colon: some View {
        VStack(spacing: plateHeight * 0.16) {
            Circle().frame(width: plateHeight * 0.11)
            Circle().frame(width: plateHeight * 0.11)
        }
        .foregroundStyle(Palette.string)
        .padding(.top, plateHeight * 0.12)
    }

    private func tilt(_ index: Int) -> Double { index.isMultiple(of: 3) ? 1.3 : -1.3 }
}

private struct NumberPlate: View {
    let digit: Character
    let height: CGFloat
    let tilt: Double
    let isCalm: Bool
    let isAnimated: Bool
    @State private var previous: Character?

    var body: some View {
        VStack(spacing: -height * 0.03) {
            Capsule().fill(Color(white: 0.82).gradient).frame(width: height * 0.07, height: height * 0.15).zIndex(1)
            if isAnimated { moving } else { PlateFace(digit: digit, height: height) }
        }
        .rotationEffect(.degrees(tilt), anchor: .top)
        .onChange(of: digit) { old, _ in previous = old }
    }

    private var moving: some View {
        let front = PlateFace(digit: digit, height: height)
        let back = PlateFace(digit: previous ?? digit, height: height)
        let swing = isCalm ? 0.0 : 5.0
        let beat = isCalm ? 0.08 : 0.26
        return front.hidden()
            .keyframeAnimator(initialValue: PlateMotion(), trigger: digit) { _, motion in
                (motion.isShowingBack ? back : front)
                    .scaleEffect(y: motion.height, anchor: .top)
                    .rotationEffect(.degrees(motion.swing), anchor: .top)
            } keyframes: { _ in
                KeyframeTrack(\.turn) {
                    MoveKeyframe(0)
                    CubicKeyframe(1, duration: 0.32)
                }
                KeyframeTrack(\.swing) {
                    CubicKeyframe(swing, duration: beat)
                    CubicKeyframe(-swing * 0.7, duration: beat)
                    CubicKeyframe(swing * 0.3, duration: beat)
                    CubicKeyframe(0, duration: beat)
                }
            }
    }
}

private struct PlateFace: View {
    let digit: Character
    let height: CGFloat

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: height * 0.07) }

    var body: some View {
        ZStack {
            shape.fill(.black.opacity(0.28)).offset(x: height * 0.015, y: height * 0.045)
            shape.fill(.white)
            shape.inset(by: height * 0.045).stroke(Palette.red, lineWidth: height * 0.022)
            SignText(String(digit), size: height * 0.6).foregroundStyle(Palette.navy).fixedSize()
        }
        .frame(width: height * 0.7, height: height * 0.88)
    }
}

private struct PlateMotion {
    var turn = 1.0
    var swing = 0.0

    var isShowingBack: Bool { turn < 0.5 }
    var height: Double { max(0.02, abs(cos(turn * .pi))) }
}
