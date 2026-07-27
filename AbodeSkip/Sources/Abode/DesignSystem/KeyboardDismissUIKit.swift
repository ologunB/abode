import SwiftUI
#if os(iOS)
import UIKit
#endif

/// Dismisses the keyboard when the user taps away from a field.
///
/// iOS installs a window-wide tap recogniser (runs alongside every other
/// gesture, ignores taps on controls). Android/Compose dismisses the soft
/// keyboard on outside taps by default, so there it's a no-op.
extension View {
    @ViewBuilder
    func dismissesKeyboardOnTap() -> some View {
        #if os(iOS)
        self.background(KeyboardDismissOnTap())
        #else
        self
        #endif
    }
}

#if os(iOS)
private struct KeyboardDismissOnTap: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        guard !context.coordinator.isInstalled else { return }
        DispatchQueue.main.async {
            guard !context.coordinator.isInstalled, let window = uiView.window else { return }
            let tap = UITapGestureRecognizer(
                target: context.coordinator,
                action: #selector(Coordinator.endEditing)
            )
            tap.cancelsTouchesInView = false
            tap.delegate = context.coordinator
            window.addGestureRecognizer(tap)
            context.coordinator.isInstalled = true
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var isInstalled = false

        @objc func endEditing(_ recogniser: UITapGestureRecognizer) {
            recogniser.view?.endEditing(true)
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool { true }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldReceive touch: UITouch
        ) -> Bool {
            !(touch.view is UIControl)
        }
    }
}
#endif
