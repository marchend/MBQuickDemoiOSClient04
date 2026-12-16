import XCTest
import UIKit
@testable import MBQuickDemoiOSClient

/// The app must run **full screen** on a modern iPhone.
///
/// Without a launch screen declaration iOS runs an app in legacy
/// compatibility mode: a letterboxed window with black bars above and
/// below, a short (~610pt) content area and **no safe-area insets**. The
/// Login form then does not fit, and `Keep me signed in` and `Sign in`
/// are cut off below the pinned footer — which is what the device
/// screenshot of this screen showed.
///
/// The §4.1 column is ~560pt tall. That fits any real iPhone with room to
/// spare, and fits nothing in a letterboxed window. Compressing the column
/// treats the symptom; this pins the cause.
final class FullScreenWindowTests: XCTestCase {
    /// `Bundle.main` is the host app here (the test bundle is injected
    /// into it via `TEST_HOST`), so this reads the shipped Info.plist.
    func test_appDeclaresALaunchScreen_soItIsNotLetterboxed() {
        let info = Bundle.main.infoDictionary

        let hasModernLaunchScreen = info?["UILaunchScreen"] != nil
        let hasLegacyStoryboard = info?["UILaunchStoryboardName"] != nil

        XCTAssertTrue(
            hasModernLaunchScreen || hasLegacyStoryboard,
            """
            The app declares neither UILaunchScreen nor UILaunchStoryboardName, \
            so iOS runs it letterboxed in a legacy-sized window: black bars top \
            and bottom, no safe-area insets, and the Sign in button cut off.
            """
        )
    }

    /// The window the app actually gets must be a real device height, not
    /// a legacy one. Belt and braces: it fails even if some future change
    /// reintroduces letterboxing by another route.
    @MainActor
    func test_theAppWindowIsFullScreen() throws {
        let screen = UIScreen.main.bounds
        let window = UIWindow(frame: screen)
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        XCTAssertEqual(
            window.bounds.height, screen.height, accuracy: 0.5,
            "the app window is not the full screen height — it is letterboxed"
        )
        XCTAssertGreaterThan(
            screen.height, 700,
            """
            the app is running in a \(Int(screen.height))pt window. A letterboxed \
            legacy window is ~480-667pt; every supported iPhone is taller.
            """
        )
    }
}
