import SwiftUI

/// Cross-platform shims.
///
/// The Skip package also compiles for macOS during local `swift build`, where a
/// few iOS/Android SwiftUI APIs are unavailable. These helpers no-op on macOS
/// and forward everywhere else, so one call site works on iOS, Android and the
/// macOS dev build alike.
extension View {
    @ViewBuilder
    func hideNavigationBar() -> some View {
        #if os(macOS)
        self
        #else
        self.navigationBarHidden(true)
        #endif
    }

    /// `.keyboardType(.numberPad)` is iOS/Android-only; no-op on the macOS build.
    @ViewBuilder
    func numberPadKeyboard() -> some View {
        #if os(macOS)
        self
        #else
        self.keyboardType(.numberPad)
        #endif
    }

    /// The inline calendar style. `.graphical` exists on iOS; SkipSwiftUI/Android
    /// has no graphical style, so the default (a compact field/dialog) is used.
    @ViewBuilder
    func calendarStyle() -> some View {
        #if os(iOS)
        self.datePickerStyle(.graphical)
        #else
        self.datePickerStyle(.compact)
        #endif
    }

    /// Compact text-field height. Android's `TextField` maps to a Material
    /// `OutlinedTextField` whose default content padding makes it ~56dp tall;
    /// this trims it to the design's ~36pt. No-op on iOS (already correct).
    @ViewBuilder
    func compactField() -> some View {
        #if os(iOS)
        self
        #else
        self.textFieldContentPadding(top: 6, leading: 8, bottom: 6, trailing: 8)
        #endif
    }
}
