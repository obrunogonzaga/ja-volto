import SwiftUI

enum Palette {
    static let tomato = Color(red: 0.80, green: 0.20, blue: 0.125)
    static let blue = Color(red: 0.137, green: 0.341, blue: 0.769)
    static let marks = Color(red: 0.227, green: 0.149, blue: 0.125)

    static func band(_ phase: Phase) -> Color { phase == .rest ? blue : tomato }
}

struct Wedge: Shape {
    var minutes: Double

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let start = Angle.degrees(-90)
        let end = Angle.degrees(-90 - min(minutes, 59.99) * 6)
        var path = Path()
        path.move(to: center)
        path.addArc(center: center, radius: min(rect.width, rect.height) / 2, startAngle: start, endAngle: end, clockwise: true)
        path.closeSubpath()
        return path
    }
}

struct DialView: View {
    let minutes: Double
    let phase: Phase
    var showsNumbers = true
    var isMonochrome = false

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            ZStack {
                face(size)
                DialMarks(showsNumbers: showsNumbers, color: isMonochrome ? .primary : Palette.marks)
                wedge(size)
                knob(size)
            }
            .frame(width: size, height: size)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel("Mostrador: \(Texts.minutes(Int(minutes.rounded(.up))))")
    }

    @ViewBuilder private func face(_ size: CGFloat) -> some View {
        if isMonochrome {
            Circle().strokeBorder(.primary, lineWidth: size * 0.025)
        } else {
            Circle().fill(.black.opacity(0.2)).offset(x: size * 0.015, y: size * 0.03)
            Circle().fill(.white)
        }
    }

    private func wedge(_ size: CGFloat) -> some View {
        Wedge(minutes: minutes)
            .fill(isMonochrome ? Color.primary : Palette.band(phase))
            .frame(width: size * wedgeScale, height: size * wedgeScale)
    }

    @ViewBuilder private func knob(_ size: CGFloat) -> some View {
        if !isMonochrome {
            Circle().fill(.white).frame(width: size * 0.11).shadow(color: .black.opacity(0.25), radius: size * 0.01, y: size * 0.01)
        }
    }

    private var wedgeScale: CGFloat { showsNumbers ? 0.67 : 0.76 }
}

private struct DialMarks: View {
    let showsNumbers: Bool
    let color: Color

    var body: some View {
        Canvas { context, size in
            let radius = min(size.width, size.height) / 2
            for minute in stride(from: 0, to: 60, by: showsNumbers ? 1 : 5) {
                drawTick(minute, radius: radius, in: context)
                if showsNumbers, minute.isMultiple(of: 5) { drawNumber(minute, radius: radius, in: context) }
            }
        }
    }

    private func point(_ minute: Int, distance: CGFloat, radius: CGFloat) -> CGPoint {
        let angle = Double(minute) * .pi / 30
        return CGPoint(x: radius - distance * radius * sin(angle), y: radius - distance * radius * cos(angle))
    }

    private func drawTick(_ minute: Int, radius: CGFloat, in context: GraphicsContext) {
        let isMajor = minute.isMultiple(of: 5)
        let inner: CGFloat = showsNumbers ? 0.70 : 0.82
        var path = Path()
        path.move(to: point(minute, distance: inner, radius: radius))
        path.addLine(to: point(minute, distance: inner + (isMajor ? 0.07 : 0.035), radius: radius))
        context.stroke(path, with: .color(color), lineWidth: radius * (isMajor ? 0.02 : 0.009))
    }

    private func drawNumber(_ minute: Int, radius: CGFloat, in context: GraphicsContext) {
        let label = Text("\(minute)").font(.system(size: radius * 0.115, weight: .semibold, design: .rounded)).foregroundStyle(color)
        context.draw(label, at: point(minute, distance: 0.88, radius: radius))
    }
}
