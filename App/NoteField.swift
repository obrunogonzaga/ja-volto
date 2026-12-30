import SwiftUI

struct NoteField: View {
    let controller: FocusController
    let tagLimit: Int

    private var note: String { controller.data.note }
    private var tags: [String] { controller.data.recentTags(tagLimit) }

    var body: some View {
        VStack(spacing: 8) {
            field
            if !tags.isEmpty { suggestions }
        }
    }

    private var field: some View {
        TextField("Foco", text: text, prompt: Text("No que você vai focar? #tag").foregroundStyle(Palette.navy.opacity(0.65)))
            .labelsHidden()
            .textFieldStyle(.plain)
            .foregroundStyle(Palette.navy)
            .tint(Palette.red)
            .onSubmit { if controller.data.phase == .idle { controller.start() } }
            .padding(.horizontal, 16)
            .padding(.vertical, 7)
            .background(TapeStrip().fill(Palette.string).shadow(color: .black.opacity(0.25), radius: 1, y: 1.5))
            .environment(\.colorScheme, .light)
            .accessibilityLabel("No que você vai focar")
    }

    private var suggestions: some View {
        HStack(spacing: 6) {
            ForEach(tags, id: \.self) { tag in
                let isOn = FocusNote.tags(in: note).contains(tag)
                Button("#\(tag)") { controller.setNote(FocusNote.toggling(tag, in: note)) }
                    .buttonStyle(TagButton(isOn: isOn))
                    .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    private var text: Binding<String> {
        Binding(get: { controller.data.note }, set: controller.setNote)
    }
}

private struct TagButton: ButtonStyle {
    let isOn: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption.weight(.semibold))
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(isOn ? Palette.navy : .white)
            .background(RoundedRectangle(cornerRadius: 4).fill(isOn ? Palette.yellow : Palette.doorShade))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

private struct TapeStrip: Shape {
    private static let teeth = 5
    private static let depth: CGFloat = 3

    func path(in rect: CGRect) -> Path {
        let step = rect.height / CGFloat(Self.teeth * 2)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        for index in 1...Self.teeth * 2 {
            path.addLine(to: CGPoint(x: rect.maxX - (index.isMultiple(of: 2) ? 0 : Self.depth), y: rect.minY + step * CGFloat(index)))
        }
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        for index in 1..<Self.teeth * 2 {
            path.addLine(to: CGPoint(x: rect.minX + (index.isMultiple(of: 2) ? 0 : Self.depth), y: rect.maxY - step * CGFloat(index)))
        }
        path.closeSubpath()
        return path
    }
}
