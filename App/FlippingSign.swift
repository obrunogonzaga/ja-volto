import SwiftUI

struct FlippingSign: View {
    let sign: Sign
    @State private var previous: Sign?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if reduceMotion {
            SignView(sign: sign)
        } else {
            moving
        }
    }

    private var moving: some View {
        let front = sign
        let back = previous ?? sign
        return ZStack {
            Color.clear.aspectRatio(SignLayout.size, contentMode: .fit)
                .keyframeAnimator(initialValue: Motion(), trigger: sign) { _, motion in
                    HangingBoard(sign: motion.isShowingBack ? back : front)
                        .scaleEffect(x: motion.width, anchor: SignLayout.pivot)
                        .rotationEffect(.degrees(motion.swing), anchor: SignLayout.pivot)
                } keyframes: { _ in
                    KeyframeTrack(\.turn) {
                        MoveKeyframe(0)
                        CubicKeyframe(1, duration: 0.5)
                    }
                    KeyframeTrack(\.swing) {
                        CubicKeyframe(9, duration: 0.3)
                        CubicKeyframe(-6, duration: 0.4)
                        CubicKeyframe(3.5, duration: 0.4)
                        CubicKeyframe(-1.5, duration: 0.4)
                        CubicKeyframe(0, duration: 0.4)
                    }
                }
            Nail()
        }
        .onChange(of: sign) { old, _ in previous = old }
    }
}

private struct Motion {
    var turn = 1.0
    var swing = 0.0

    var isShowingBack: Bool { turn < 0.5 }
    var width: Double { max(0.02, abs(cos(turn * .pi))) }
}
