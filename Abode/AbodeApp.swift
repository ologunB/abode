import SwiftUI

@main
struct AbodeApp: App {
    init() {
        // Surfaces a failed font registration in the console rather than as a
        // silently wrong-looking screen.
        AbodeFonts.logResolution()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
