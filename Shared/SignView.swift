import SwiftUI

struct SignView: View {
    let sign: Sign
    var isMonochrome = false

    var body: some View {
        ZStack {
            HangingBoard(sign: sign, isMonochrome: isMonochrome)
            Nail(isMonochrome: isMonochrome)
        }
    }
}

enum SignLayout {
    static let size = CGSize(width: 220, height: 184)
    static let nail = CGPoint(x: 110, y: 12)
    static let pivot = UnitPoint(x: nail.x / size.width, y: nail.y / size.height)
    static let holes = [CGPoint(x: 34, y: 80), CGPoint(x: 186, y: 78)]
    static let board = [CGPoint(x: 11, y: 69), CGPoint(x: 206, y: 66), CGPoint(x: 209, y: 173), CGPoint(x: 9, y: 176)]
    static let border = [CGPoint(x: 19, y: 77), CGPoint(x: 198, y: 74), CGPoint(x: 201, y: 165), CGPoint(x: 17, y: 168)]
    static let tilt = Angle.degrees(-4)
}

private struct Outline: Shape {
    let points: [CGPoint]
    var isClosed = true

    func path(in rect: CGRect) -> Path {
        let scale = rect.width / SignLayout.size.width
        var path = Path()
        path.addLines(points.map { CGPoint(x: $0.x * scale, y: $0.y * scale) })
        if isClosed { path.closeSubpath() }
        return path
    }
}

struct Nail: View {
    var isMonochrome = false

    var body: some View {
        GeometryReader { proxy in
            let scale = proxy.size.width / SignLayout.size.width
            Circle()
                .fill(isMonochrome ? AnyShapeStyle(.white) : AnyShapeStyle(Color(white: 0.82).gradient))
                .frame(width: 10 * scale, height: 10 * scale)
                .position(x: SignLayout.nail.x * scale, y: SignLayout.nail.y * scale)
        }
        .aspectRatio(SignLayout.size, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

struct HangingBoard: View {
    let sign: Sign
    var isMonochrome = false

    var body: some View {
        GeometryReader { proxy in
            let scale = proxy.size.width / SignLayout.size.width
            ZStack {
                string(scale)
                if isMonochrome { monochromeBoard(scale) } else { paintedBoard(scale) }
                lettering(scale)
            }
        }
        .aspectRatio(SignLayout.size, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel("Placa: \(sign.title), \(sign.subtitle)")
    }

    private func string(_ scale: CGFloat) -> some View {
        Outline(points: [SignLayout.holes[0], SignLayout.nail, SignLayout.holes[1]], isClosed: false)
            .stroke(isMonochrome ? .white : Palette.string, style: StrokeStyle(lineWidth: 2.4 * scale, lineJoin: .round))
    }

    private func monochromeBoard(_ scale: CGFloat) -> some View {
        Outline(points: SignLayout.board).stroke(.white, lineWidth: 4 * scale)
    }

    private func paintedBoard(_ scale: CGFloat) -> some View {
        ZStack {
            Outline(points: SignLayout.board).fill(.black.opacity(0.28)).offset(x: 2 * scale, y: 6 * scale)
            Outline(points: SignLayout.board).fill(sign.board)
            Outline(points: SignLayout.border).stroke(sign.detail, lineWidth: 2.6 * scale)
            ForEach(SignLayout.holes, id: \.x) { hole in
                Circle().fill(Palette.doorShade).frame(width: 7 * scale).position(x: hole.x * scale, y: hole.y * scale)
            }
        }
    }

    private func lettering(_ scale: CGFloat) -> some View {
        ZStack {
            line(sign.title, size: 43, color: sign.ink, y: 109, scale: scale)
            line(sign.subtitle, size: 20, color: sign.detail, y: 145, scale: scale)
        }
        .rotationEffect(SignLayout.tilt, anchor: UnitPoint(x: 0.5, y: 0.66))
    }

    private func line(_ text: String, size: CGFloat, color: Color, y: CGFloat, scale: CGFloat) -> some View {
        SignText(text, size: size * scale)
            .foregroundStyle(isMonochrome ? .white : color)
            .minimumScaleFactor(0.5)
            .frame(width: 176 * scale)
            .position(x: 110 * scale, y: y * scale)
    }
}
