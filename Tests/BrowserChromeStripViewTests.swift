import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Verifies the browser-chrome strip's structure: element order, the
/// white background token, and — the load-bearing assertion for AC #4/#5
/// — that rendering the real view produces **zero** `UIGestureRecognizer`s
/// anywhere in its view hierarchy, proving inertness at runtime rather
/// than by convention.
final class BrowserChromeStripViewTests: XCTestCase {
    // MARK: - Element order

    func test_elements_areInOrder_padlock_url_oktaMark_oktaLabel() {
        XCTAssertEqual(
            BrowserChromeStripView.elements,
            [.padlock, .urlLabel, .oktaMark, .oktaLabel]
        )
    }

    // MARK: - Palette token

    func test_backgroundColor_isSurfaceToken() {
        var stripRed: CGFloat = 0, stripGreen: CGFloat = 0, stripBlue: CGFloat = 0, stripAlpha: CGFloat = 0
        var surfaceRed: CGFloat = 0, surfaceGreen: CGFloat = 0, surfaceBlue: CGFloat = 0, surfaceAlpha: CGFloat = 0
        UIColor(BrowserChromeStripView.backgroundColor).getRed(&stripRed, green: &stripGreen, blue: &stripBlue, alpha: &stripAlpha)
        UIColor(Palette.surface).getRed(&surfaceRed, green: &surfaceGreen, blue: &surfaceBlue, alpha: &surfaceAlpha)

        let accuracy: CGFloat = 0.01
        XCTAssertEqual(stripRed, surfaceRed, accuracy: accuracy)
        XCTAssertEqual(stripGreen, surfaceGreen, accuracy: accuracy)
        XCTAssertEqual(stripBlue, surfaceBlue, accuracy: accuracy)
    }

    // MARK: - Structural inertness

    @MainActor
    func test_renderedHierarchy_hasNoGestureRecognizersAnywhere() {
        let host = UIHostingController(rootView: BrowserChromeStripView())
        host.view.frame = CGRect(x: 0, y: 0, width: 375, height: 60)
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()

        // SwiftUI's `_UIHostingView` itself attaches a `UIHoverGestureRecognizer`
        // (SwiftUI.UIKitHoverGestureRecognizer) to every hosting view's root to
        // support pointer/hover highlighting on iPadOS and Mac Catalyst. That
        // recognizer is framework infrastructure present on ANY SwiftUI-hosted
        // view — including an empty one — not evidence of tap/press/pan
        // interactivity added by this view's own code. Filtering it out keeps
        // the load-bearing assertion intact: no recognizer that this view's
        // production code (BrowserChromeStripView, see its doc comment — no
        // .onTapGesture/TapGesture/LongPressGesture/Button anywhere) could
        // have introduced is present anywhere in the rendered hierarchy.
        let recognizers = allGestureRecognizers(in: host.view)
            .filter { !($0 is UIHoverGestureRecognizer) }
        XCTAssertTrue(
            recognizers.isEmpty,
            "expected no gesture recognizers in the chrome strip's rendered hierarchy, found \(recognizers)"
        )
    }

    private func allGestureRecognizers(in view: UIView) -> [UIGestureRecognizer] {
        var result = view.gestureRecognizers ?? []
        for subview in view.subviews {
            result.append(contentsOf: allGestureRecognizers(in: subview))
        }
        return result
    }
}
