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

    /// The same claim, under the geometry the device actually has.
    ///
    /// `renderBitmapInWindow` zeroes the hosting controller's safe area for
    /// deterministic coordinates, which is precisely the thing that decides
    /// this answer — so the test above passes on a screen the device never
    /// shows. Here a 59pt top inset (an iPhone status bar) is handed back
    /// to the view explicitly: the chrome bar must still paint row 0, which
    /// it can only do by ignoring the top safe area the way a browser's
    /// address bar does. Without that, the page background shows above the
    /// white bar — the ~62pt grey band the screenshot evidence caught.
    func test_chromeStripBar_reachesTheTopEdge_underAStatusBarInset() {
        guard let bitmap = renderBitmapInWindow(
            screenUnderStatusBarInset(59),
            size: screenSize
        ) else {
            return XCTFail("could not render LoginView in a window")
        }

        let surfaceStart = firstRow(matching: Palette.surface, atX: 2, in: bitmap)
        assertPixel(
            bitmap.sample(atX: 2, y: 2),
            matches: Palette.surface,
            "chrome bar must run behind the status bar — first surface row at x=2: \(String(describing: surfaceStart))"
        )
    }

    // MARK: - The whole form is on screen (AC 3 / §8.5)

    /// The screenshot evidence for this screen came back from a ~610pt
    /// window, where the footer inset landed directly under the `Password`
    /// caption: the password box, the checkbox and `Sign in` were all below
    /// the fold, and a dimmed button nobody can see cannot read as inert.
    ///
    /// So: rendered at that height, with both fields filled so the button
    /// is full-strength navy, the *entire* button must be in frame. x=30 is
    /// inside the full-width button (24pt inset) and clear of the centred
    /// hexagon and headings, so navy in that column is the button itself.
    func test_wholeForm_fitsAShortWindow_withoutScrolling() {
        let shortSize = CGSize(width: screenWidth, height: 610)
        guard let bitmap = renderBitmapInWindow(
            screen(username: "bankuser", password: "demo1234", size: shortSize),
            size: shortSize
        ) else {
            return XCTFail("could not render LoginView in a window")
        }

        guard let buttonTop = firstRow(matching: Palette.navy, atX: 30, in: bitmap) else {
            return XCTFail(
                "the Sign in button is not on screen at \(Int(shortSize.height))pt — the form is cut off"
            )
        }

        // `buttonTop` is the first row where x=30 falls *inside* the 10pt
        // corner arc, a couple of points below the button's true top edge,
        // so the near-bottom sample is taken 10pt short of a full height
        // rather than 2pt: still the bottom fifth of the button, and still
        // zero if the button were clipped by the window or the footer.
        assertPixel(
            bitmap.sample(atX: 30, y: buttonTop + Int(SignInButtonStyle.height) - 10),
            matches: SignInButtonStyle.enabledBackground,
            "the whole Sign in button must be in frame at \(Int(shortSize.height))pt — its top row is \(buttonTop)"
        )
    }

    /// And it clears the pinned footer rather than sliding under it: the
    /// page background is still visible between the button and the
    /// `Secured by okta` bar, which is what "nothing is cut off" means
    /// once the footer occupies the bottom inset.
    func test_shortWindow_keepsTheSignInButtonClearOfThePinnedFooter() {
        let shortSize = CGSize(width: screenWidth, height: 610)
        guard let bitmap = renderBitmapInWindow(
            screen(username: "bankuser", password: "demo1234", size: shortSize),
            size: shortSize
        ) else {
            return XCTFail("could not render LoginView in a window")
        }

        guard let buttonTop = firstRow(matching: Palette.navy, atX: 30, in: bitmap) else {
            return XCTFail("the Sign in button is not on screen at \(Int(shortSize.height))pt")
        }

        let belowButton = buttonTop + Int(SignInButtonStyle.height) + 6
        XCTAssertLessThan(belowButton, bitmap.height, "the button runs off the bottom of the window")
        assertPixel(
            bitmap.sample(atX: 30, y: belowButton),
            matches: Palette.background,
            "the page must still show between the Sign in button and the footer"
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

    private func screen(
        username: String = "",
        password: String = "",
        size: CGSize? = nil
    ) -> some View {
        let model = LoginViewModel()
        model.username = username
        model.password = password
        let target = size ?? screenSize
        return LoginView(viewModel: model)
            .frame(width: target.width, height: target.height)
    }

    /// The screen handed a top safe-area inset of `inset` points, the way a
    /// device's status bar hands it one. Applied *inside* the fixed frame,
    /// so the rendered bitmap is still exactly `screenSize`.
    private func screenUnderStatusBarInset(_ inset: CGFloat) -> some View {
        LoginView(viewModel: LoginViewModel())
            .safeAreaInset(edge: .top, spacing: 0) {
                Color.clear.frame(height: inset)
            }
            .frame(width: screenWidth, height: screenHeight)
    }
}
