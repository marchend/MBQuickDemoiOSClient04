import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// The Login screen as a whole: the §4.1 top-to-bottom order (AC 1), the
/// strings drawn character for character, the footer pinned to the bottom
/// edge (AC 10) and the palette audit (AC 11 — navy, white and greys only,
/// no other hue anywhere on screen).
///
/// The screen is rendered at iPhone size and its pixels are sampled, so
/// these fail if `body` drifts from the declared order/colours rather than
/// merely restating the constants back to themselves.
@MainActor
final class LoginViewTests: XCTestCase {
    private let screenWidth: CGFloat = 390
    private let screenHeight: CGFloat = 844
    private var screenSize: CGSize { CGSize(width: screenWidth, height: screenHeight) }

    // MARK: - Section order (AC 1)

    func test_sections_areInTheBriefOrder_topToBottom() {
        XCTAssertEqual(
            LoginView.sectionOrder,
            [
                .chromeStrip,
                .logo,
                .title,
                .subtitle,
                .usernameField,
                .passwordField,
                .hint,
                .keepSignedIn,
                .signInButton
            ]
        )
    }

    /// AC 4/5 place the hint *under the password field* specifically.
    func test_hint_sitsDirectlyBeneathThePasswordField() {
        guard let passwordIndex = LoginView.sectionOrder.firstIndex(of: .passwordField),
              let hintIndex = LoginView.sectionOrder.firstIndex(of: .hint) else {
            return XCTFail("the password field and the hint must both be on screen")
        }

        XCTAssertEqual(hintIndex, passwordIndex + 1)
    }

    // MARK: - Strings, character for character (AC 1)

    func test_titleAndSubtitle_areDrawnCharacterForCharacter() {
        XCTAssertEqual(LoginView.titleText, "Acme Bank")
        XCTAssertEqual(LoginView.subtitleText, "Sign in to your account")
    }

    func test_footerText_isDrawnCharacterForCharacter() {
        XCTAssertEqual(LoginFooterView.text, "Secured by okta")
    }

    // MARK: - Footer pinned to the bottom (AC 10)

    /// The footer bar is `Palette.surface` and the page behind it is
    /// `Palette.background`, two tokens that differ by ~5% per channel —
    /// enough to tell apart, so sampling proves the bar really is at the
    /// bottom edge rather than floating at the end of the content.
    func test_footerBar_paintsTheBottomEdge_withThePageBehindItAbove() {
        guard let bitmap = renderBitmap(screen()) else {
            return XCTFail("ImageRenderer produced no image for LoginView")
        }

        XCTAssertEqual(CGFloat(bitmap.height), screenHeight, accuracy: 1)

        // 24pt up from the bottom edge, left of the centred footer content.
        assertPixel(
            bitmap.sample(atX: 10, y: bitmap.height - 24),
            matches: LoginFooterView.backgroundColor,
            "footer bar at the bottom edge"
        )
        // Well above it, past the end of the form: the page itself.
        assertPixel(
            bitmap.sample(atX: 10, y: 700),
            matches: Palette.background,
            "page background above the footer"
        )
    }

    /// The browser-chrome strip is the first thing on screen (AC 1): its
    /// white bar reaches the very top edge.
    ///
    /// Rendered through a real hosting controller rather than
    /// `ImageRenderer` (see `renderBitmapInWindow`). Everything above the
    /// footer lives in a `ScrollView` whose column carries a `TextField`
    /// and a `SecureField`, and `ImageRenderer` cannot flatten those: it
    /// logs `Unable to render flattened version of
    /// PlatformViewRepresentableAdaptor<PlatformTextFieldAdaptor>` and the
    /// scrolling column never reaches the bitmap, which leaves the page
    /// background showing through at every coordinate the column occupies.
    /// Sampling that image says nothing about what the device draws.
    func test_chromeStripBar_paintsTheTopEdge() {
        guard let bitmap = renderBitmapInWindow(screen(), size: screenSize) else {
            return XCTFail("could not render LoginView in a window")
        }

        // Reported so a failure says *where* the white bar starts rather
        // than only that the top edge is not white.
        let surfaceStart = firstRow(matching: Palette.surface, atX: 2, in: bitmap)
        assertPixel(
            bitmap.sample(atX: 2, y: 2),
            matches: Palette.surface,
            "chrome strip bar at the top edge — first surface row at x=2: \(String(describing: surfaceStart))"
        )
    }

    // MARK: - The hint actually appears (AC 4 / AC 5)

    /// With one field filled the hint is drawn in `textSecondary`, so the
    /// screen carries strictly more of that token than the resting state
    /// does. Fails if the hint is declared but never rendered.
    ///
    /// The *password* is the field filled here on purpose: its content
    /// renders as mask dots rather than glyphs, so the hint's own line is
    /// the substantial new text between the two renders.
    ///
    /// Rendered through a hosting controller for the same reason as the
    /// chrome-strip test above: the hint sits inside the `ScrollView`,
    /// which `ImageRenderer` leaves out of the bitmap once the column
    /// contains a `TextField`/`SecureField` it cannot flatten — so both
    /// states come back with identical ink and the comparison proves
    /// nothing.
    func test_halfFilledForm_drawsMoreSecondaryTextThanTheRestingState() {
        guard let resting = renderBitmapInWindow(screen(), size: screenSize),
              let halfFilled = renderBitmapInWindow(
                  screen(password: "demo1234"),
                  size: screenSize
              ) else {
            return XCTFail("could not render LoginView in a window")
        }

        let restingInk = resting.opaquePixelCount(matching: Palette.textSecondary, accuracy: 0.1)
        let hintInk = halfFilled.opaquePixelCount(matching: Palette.textSecondary, accuracy: 0.1)

        XCTAssertGreaterThan(
            restingInk,
            0,
            "sanity: the subtitle and the field captions are drawn in textSecondary"
        )
        XCTAssertGreaterThan(
            hintInk,
            restingInk,
            "expected the hint \"\(LoginViewModel.hintText)\" to be drawn under the password field"
        )
    }

    // MARK: - Palette audit (AC 11)

    /// Every pixel on the screen must be navy, white, a grey, or a blend of
    /// those — no red, no green, and above all no system-accent blue, the
    /// exact failure the brief calls out for the username placeholder.
    ///
    /// Rendered through a real hosting controller rather than
    /// `ImageRenderer`: the screen contains a `TextField` and a
    /// `SecureField`, which `ImageRenderer` cannot flatten — it replaces
    /// each with an amber diagnostic rectangle and draws none of the
    /// fields' own pixels, so an audit over that bitmap would both report
    /// a hue the device never shows and miss the system-tinted drawing
    /// this test exists to catch (see `renderBitmapInWindow`).
    func test_wholeScreen_usesNoHueOutsideTheBriefPalette() {
        for state in [("", ""), ("bankuser", ""), ("bankuser", "demo1234")] {
            guard let bitmap = renderBitmapInWindow(
                screen(username: state.0, password: state.1),
                size: CGSize(width: screenWidth, height: screenHeight)
            ) else {
                return XCTFail("could not render LoginView in a window")
            }

            XCTAssertNil(
                firstOffPalettePixel(in: bitmap, sampleEvery: 2),
                "off-palette hue with username=\"\(state.0)\" password=\"\(state.1)\""
            )
        }
    }

    // MARK: - Fixtures

    private func screen(username: String = "", password: String = "") -> some View {
        let model = LoginViewModel()
        model.username = username
        model.password = password
        return LoginView(viewModel: model)
            .frame(width: screenWidth, height: screenHeight)
    }
}
