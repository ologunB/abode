import SwiftUI
import UIKit

/// Installs a window-wide tap recogniser that ends editing.
///
/// Attached once at the root rather than per screen. `cancelsTouchesInView` is
/// false and the recogniser runs simultaneously with every other gesture, so
/// buttons, scrolling, swipes and the map's own tap handling all still fire —
/// resigning first responder is only ever a side effect.
struct KeyboardDismissOnTap: UIViewRepresentable {

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        guard !context.coordinator.isInstalled else { return }
        // The view has no window until it is in the hierarchy, so this retries
        // on each update until it lands.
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
        ) -> Bool {
            true
        }

        /// Never swallow a touch that a control is already handling.
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldReceive touch: UITouch
        ) -> Bool {
            !(touch.view is UIControl)
        }
    }
}

extension View {
    /// Dismisses the keyboard when the user taps away from a field.
    func dismissesKeyboardOnTap() -> some View {
        background(KeyboardDismissOnTap())
    }
}
