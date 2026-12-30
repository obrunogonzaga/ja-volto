import CoreGraphics

enum FloatingSpot {
    static func origin(saved: CGPoint?, size: CGSize, screens: [CGRect]) -> CGPoint {
        guard let main = screens.first else { return saved ?? .zero }
        guard let saved, let screen = screens.first(where: { $0.contains(center(saved, size)) }) else {
            return CGPoint(x: main.maxX - size.width, y: main.maxY - size.height)
        }
        return CGPoint(
            x: min(max(saved.x, screen.minX), screen.maxX - size.width),
            y: min(max(saved.y, screen.minY), screen.maxY - size.height)
        )
    }

    private static func center(_ origin: CGPoint, _ size: CGSize) -> CGPoint {
        CGPoint(x: origin.x + size.width / 2, y: origin.y + size.height / 2)
    }
}
