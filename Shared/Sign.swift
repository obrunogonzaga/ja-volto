import SwiftUI

struct Sign: Equatable, Sendable {
    let phase: Phase
    let title: String
    let subtitle: String

    init(_ data: FocusData) {
        phase = data.phase
        let time = data.endsAt.map(Texts.hour) ?? ""
        switch data.phase {
        case .idle: (title, subtitle) = ("Tô aqui", "pode chamar")
        case .focus: (title, subtitle) = ("Já volto", "às \(time)")
        case .rest: (title, subtitle) = ("Cafezinho", "até \(time)")
        }
    }

    init(countdown data: FocusData, minutes: Int) {
        phase = data.phase
        title = "\(minutes) min"
        let time = data.endsAt.map(Texts.hour) ?? ""
        subtitle = data.phase == .rest ? "café até \(time)" : "volto às \(time)"
    }

    var board: Color {
        switch phase {
        case .idle: .white
        case .focus: Palette.yellow
        case .rest: Palette.blue
        }
    }

    var ink: Color {
        switch phase {
        case .idle: Palette.navy
        case .focus: Palette.red
        case .rest: .white
        }
    }

    var detail: Color {
        switch phase {
        case .idle: Palette.red
        case .focus: Palette.navy
        case .rest: Palette.yellow
        }
    }
}
