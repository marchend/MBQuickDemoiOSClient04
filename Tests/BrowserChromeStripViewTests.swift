import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Verifies the browser-chrome strip's structure: element order, the exact
/// drawn strings, the white background token (pinned by hex *and* sampled
/// from the rendered view), the padlock's vector geometry, and — the
/// load-bearing assertion for AC #4/#5 — that neither the strip's view
/// tree nor those of the marks it composes contain any interactive or
/// web-backed element. That assertion ships with a **negative control**
/// (deliberately tappable fixtures that must trip the same check), so it
/// is known to be capable of failing rather than merely green.
final class BrowserChromeStripViewTests: XCTestCase {
    // MARK: - Element order

    func test_elements_areInOrder_padlock_url_oktaMark_oktaLabel() {
        XCTAssertEqual(
            BrowserChromeStripView.elements,
            [.padlock, .urlLabel, .oktaMark, .oktaLabel]
        )
    }

    // MARK: - Drawn strings (character for character, brief §4)

    func test_urlText_isDrawnCharacterForCharacter() {
        XCTAssertEqual(BrowserChromeStripView.urlText, "acmebank.okta.com")
    }

    func test_oktaWordmarkText_isDrawnCharacterForCharacter() {
        XCTAssertEqual(BrowserChromeStripView.oktaWordmarkText, "okta")
    }

    // MARK: - Palette token

    // The old assertion compared `BrowserChromeStripView.backgroundColor`
    // to `Palette.surface`, which is its own definition — a tautology.
    // Pin the hex, then sample the rendered strip.

    func test_backgroundColor_isTheSurfaceHex() {
        assertColorMatchesHex(
            BrowserChromeStripView.backgroundColor,
            hexRed: 0xFF,
            hexGreen: 0xFF,
            hexBlue: 0xFF
        )
    }

    @MainActor
    func test_renderedBody_paintsTheStripInTheSurfaceToken() {
        guard let bitmap = renderBitmap(BrowserChromeStripView()) else {
            return XCTFail("ImageRenderer produced no image for BrowserChromeStripView")
        }

        // (2, 2) falls inside the strip's 12pt horizontal / 8pt vertical
        // padding, so it is background only — no glyph, no mark.
        assertPixel(bitmap.sample(atX: 2, y: 2), matches: BrowserChromeStripView.backgroundColor, "strip background")
    }

    // MARK: - Padlock geometry (vector, not an SF Symbol)

    func test_padlockBody_isNonEmpty_andSitsInTheLowerPortion() {
        let rect = CGRect(x: 0, y: 0, width: 14, height: 14)
        let bounds = PadlockBodyShape().path(in: rect).boundingRect

        XCTAssertFalse(bounds.isEmpty)
        XCTAssertGreaterThan(bounds.minY, rect.midY * 0.5)
        XCTAssertLessThanOrEqual(bounds.maxY, rect.maxY)
        XCTAssertLessThanOrEqual(bounds.width, rect.width)
    }

    func test_padlockShackle_arcsAboveTheBody() {
        let rect = CGRect(x: 0, y: 0, width: 14, height: 14)
        let shackle = PadlockShackleShape().path(in: rect).boundingRect
        let body = PadlockBodyShape().path(in: rect).boundingRect

        XCTAssertFalse(shackle.isEmpty)
        // The arc is the *upper* half-ring: it must not dip below the body's
        // top edge, otherwise it is being drawn the wrong way round.
        XCTAssertLessThanOrEqual(shackle.maxY, body.minY + 0.5)
        XCTAssertGreaterThanOrEqual(shackle.minY, rect.minY)
        XCTAssertLessThan(shackle.width, body.width)
    }

    // MARK: - Structural inertness

    // The previous `UIGestureRecognizer`-counting test has been REMOVED
    // rather than kept green. A negative control was added as review asked,
    // and it failed: hosting `BrowserChromeStripView().onTapGesture {}` — and
    // even a bare `Button` — yields exactly the same single recognizer as an
    // inert view (`["UIKitHoverGestureRecognizer"]`, measured on the iOS 26.5
    // simulator). SwiftUI does not materialise taps as per-subview UIKit
    // recognizers, so "zero recognizers" was true of *every* SwiftUI view and
    // could never have caught someone adding `.onTapGesture`. An assertion
    // that cannot fail is worse than no assertion, because it is cited as
    // proof — so the probe below is one whose negative control passes.

    /// The static type of a SwiftUI view tree, which encodes every modifier
    /// applied to it: `.onTapGesture` becomes an `_AddGestureModifier<…>`
    /// generic parameter, a `Button` is a `Button<…>`. Unlike the UIKit
    /// recognizer probe, this distinguishes a tappable view from an inert one.
    ///
    /// Limit, stated plainly: it sees the type tree of the body it is handed.
    /// It is a check on *these* bodies, not a whole-module proof — the
    /// module-wide rule still rests on `BrowserChromeStripView`'s doc comment
    /// and on review.
    private func viewTypeTree(of view: some View) -> String {
        String(describing: type(of: view))
    }

    /// Substrings that would indicate an interactive or web-backed element.
    private static let forbiddenTypeFragments = [
        "Gesture",
        "Button",
        "NavigationLink",
        "WebView",
        "Safari",
        "WebAuthentication"
    ]

    /// **Negative control.** Proves the type-tree probe can actually fail:
    /// deliberately tappable fixtures must trip the same forbidden-fragment
    /// check that the real strip is asserted to pass. If this ever stops
    /// failing-on-interactivity, the inertness test below means nothing.
    @MainActor
    func test_negativeControl_typeTreeProbe_detectsDeliberateInteractivity() {
        let tappable = viewTypeTree(of: BrowserChromeStripView().onTapGesture {})
        XCTAssertTrue(
            Self.forbiddenTypeFragments.contains(where: tappable.contains),
            "the probe is blind: a strip with .onTapGesture produced type tree \(tappable)"
        )

        let button = viewTypeTree(of: Button("tap") {})
        XCTAssertTrue(
            Self.forbiddenTypeFragments.contains(where: button.contains),
            "the probe is blind: a Button produced type tree \(button)"
        )
    }

    /// The load-bearing assertion for AC #4/#5, with the control above
    /// proving it can fail: neither the strip's own body nor the bodies of
    /// the marks it composes contain any interactive or web-backed element.
    @MainActor
    func test_stripAndItsComponents_containNoInteractiveElement() {
        let trees = [
            "BrowserChromeStripView": viewTypeTree(of: BrowserChromeStripView().body),
            "PadlockView": viewTypeTree(of: PadlockView(size: 14).body),
            "OktaMarkView": viewTypeTree(of: OktaMarkView(size: 16).body)
        ]

        for (name, tree) in trees {
            for fragment in Self.forbiddenTypeFragments {
                XCTAssertFalse(
                    tree.contains(fragment),
                    "\(name)'s view tree contains \"\(fragment)\" — it must stay inert. Tree: \(tree)"
                )
            }
        }
    }
}
