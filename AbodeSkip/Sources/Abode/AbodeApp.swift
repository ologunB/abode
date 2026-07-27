import Foundation
import SkipFuse
import SwiftUI
#if os(iOS)
import CoreText
#endif

/// A logger for the Abode module.
let logger: Logger = Logger(subsystem: "com.abode.app", category: "Abode")

/// Registers the bundled fonts on iOS.
///
/// Android resolves `Font.custom` against `res/font/` resources (handled by the
/// files placed in the Android app's res/font). iOS instead needs the fonts
/// registered with CoreText — they ship inside `Bundle.module`, not the app
/// root, and there is no `UIAppFonts` entry. Runs once at app init.
func registerBundledFonts() {
    #if os(iOS)
    for name in ["cormorant_garamond", "lora"] {
        guard let url = Bundle.module.url(forResource: name, withExtension: "ttf") else {
            logger.warning("bundled font not found: \(name).ttf")
            continue
        }
        var error: Unmanaged<CFError>?
        if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) {
            logger.warning("font registration failed for \(name): \(String(describing: error))")
        }
    }
    #endif
}

/// The shared top-level view for the app, loaded from the platform-specific App delegates below.
///
/// The default implementation merely loads the `ContentView` for the app and logs a message.
/* SKIP @bridge */public struct AbodeRootView : View {
    /* SKIP @bridge */public init() {
    }

    public var body: some View {
        RootView()
            .task {
                AbodeFonts.logResolution()
            }
    }
}

/// Global application delegate functions.
///
/// These functions can update a shared observable object to communicate app state changes to interested views.
/* SKIP @bridge */public final class AbodeAppDelegate : Sendable {
    /* SKIP @bridge */public static let shared = AbodeAppDelegate()

    private init() {
    }

    /* SKIP @bridge */public func onInit() {
        logger.debug("onInit")
        registerBundledFonts()
    }

    /* SKIP @bridge */public func onLaunch() {
        logger.debug("onLaunch")
    }

    /* SKIP @bridge */public func onResume() {
        logger.debug("onResume")
    }

    /* SKIP @bridge */public func onPause() {
        logger.debug("onPause")
    }

    /* SKIP @bridge */public func onStop() {
        logger.debug("onStop")
    }

    /* SKIP @bridge */public func onDestroy() {
        logger.debug("onDestroy")
    }

    /* SKIP @bridge */public func onLowMemory() {
        logger.debug("onLowMemory")
    }
}
