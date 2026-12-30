import SwiftUI

struct SessionRow: View {
    let session: FocusSession
    let onEdit: @MainActor @Sendable (String) -> Void

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(Texts.hour(session.startedAt)).monospacedDigit().foregroundStyle(.secondary)
            TextField("Descrição", text: Binding(get: { session.note }, set: onEdit), prompt: Text("Sem descrição"))
                .labelsHidden()
                .textFieldStyle(.plain)
            Text(Texts.duration(session.minutes)).monospacedDigit().foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

struct TagTotals: View {
    let totals: [TagTotal]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Por tag, nos últimos 7 dias").font(.headline)
            ForEach(totals) { total in
                HStack {
                    Text("#\(total.tag)").lineLimit(1)
                    Spacer()
                    Text(Texts.duration(total.minutes)).monospacedDigit().foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
