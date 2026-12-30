import SwiftUI

struct WindowVisibility: NSViewRepresentable {
    @Binding var isVisible: Bool

    func makeNSView(context: Context) -> VisibilityView {
        VisibilityView { isVisible = $0 }
    }

    func updateNSView(_ view: VisibilityView, context: Context) {}
}

final class VisibilityView: NSView {
    private let onChange: (Bool) -> Void

    init(onChange: @escaping (Bool) -> Void) {
        self.onChange = onChange
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        NotificationCenter.default.removeObserver(self)
        guard let window else { return }
        NotificationCenter.default.addObserver(self, selector: #selector(report), name: NSWindow.didChangeOcclusionStateNotification, object: window)
        DispatchQueue.main.async { [weak self] in self?.report() }
    }

    @objc private func report() {
        onChange(window?.occlusionState.contains(.visible) ?? false)
    }
}
