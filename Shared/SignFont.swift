import CoreText
import SwiftUI

enum SignFont {
    private static let name = "Knewave-Regular"

    private static let isRegistered: Bool = {
        guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { return false }
        return CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }()

    static func size(_ size: CGFloat) -> Font {
        isRegistered ? .custom(name, fixedSize: size) : .system(size: size, weight: .black, design: .rounded)
    }
}

struct SignText: View {
    let text: String
    let size: CGFloat

    private static let overhangRoom = "\u{00A0}"

    init(_ text: String, size: CGFloat) {
        self.text = text
        self.size = size
    }

    var body: some View {
        Text(Self.overhangRoom + text + Self.overhangRoom).font(SignFont.size(size)).lineLimit(1).minimumScaleFactor(0.6).accessibilityLabel(text)
    }
}

struct SignHeading: View {
    let text: String
    let size: CGFloat

    init(_ text: String, size: CGFloat) {
        self.text = text
        self.size = size
    }

    var body: some View {
        SignText(text, size: size).padding(.leading, -size * 0.26).accessibilityAddTraits(.isHeader)
    }
}
