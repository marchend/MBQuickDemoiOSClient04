import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// The Login screen's field components: the username placeholder's exact
/// colour (AC 7) and its disappearance once a value is typed (AC 8), the
/// drawn eye icon's two states (AC 2), the square checkbox (AC 9) and the
/// dimmed-but-not-recoloured `Sign in` button (AC 3/6).
///
/// Colours are asserted twice over, the way `AcmeHexagonViewTests` does it:
/// the named constant is pinned to an explicit hex (so repointing it at
/// another token fails), and the *rendered* bitmap is sampled (so `body`
/// cannot quietly stop using the constant).
final class LoginFieldComponentsTests: XCTestCase {

    /// Wide enough for the whole placeholder string to lay out.
    private let boxWidth: CGFloat = 300

    // MARK: - Username placeholder: the exact grey, never a platform default

    func test_placeholderColor_isThe8A8F98Hex() {
        assertColorMatchesHex(
            UsernameInputBox.placeholderColor,
            hexRed: 0x8A,
            hexGreen: 0x8F,
            hexBlue: 0x98
        )
    }

    func test_valueColor_isTheTextPrimaryHex_soAValueIsNearBlack() {
        assertColorMatchesHex(
            UsernameInputBox.valueColor,
            hexRed: 0x11,
            hexGreen: 0x18,
            hexBlue: 0x27
        )
    }

    /// AC 8, pinned numerically: the placeholder and a typed value are not
    /// near-neighbours on screen. `#8A8F98` sits at ~0.27 relative
    /// luminance and `#111827` at ~0.01 — a quarter of the whole range
    /// apart, which is what "obviously distinguishable" means when the
    /// screenshot pair is reviewed.
    func test_placeholderAndValue_areFarApartInLuminance() {
        let placeholder = relativeLuminance(of: UsernameInputBox.placeholderColor)
        let value = relativeLuminance(of: UsernameInputBox.valueColor)

        XCTAssertGreaterThan(
            placeholder - value,
            0.2,
            "placeholder \(placeholder) vs value \(value) — too close to tell apart at a glance"
        )
    }

    /// The load-bearing one for AC 7: the placeholder that actually renders
    /// is `#8A8F98`. Fails if someone drops the overlay and lets
    /// `TextField`'s own prompt style it (blue on iOS 26).
    @MainActor
    func test_emptyUsernameBox_rendersThePlaceholderInThe8A8F98Grey() {
        guard let bitmap = renderBitmap(emptyBox()) else {
            return XCTFail("ImageRenderer produced no image for UsernameInputBox")
        }

        // Accuracy 0.06 counts a pixel only from ~87% glyph coverage up, so
        // this is the placeholder's own colour, not an antialiased blend of
        // something else.
        let greyPixels = bitmap.opaquePixelCount(
            matching: UsernameInputBox.placeholderColor,
            accuracy: 0.06
        )
        XCTAssertGreaterThan(
            greyPixels,
            5,
            "expected the placeholder string to render in #8A8F98 — found \(greyPixels) matching pixels"
        )
    }

    /// The specific failure from the last dry run: a blue placeholder reads
    /// as a filled-in value. Nothing in the empty field may lean blue.
    ///
    /// Rendered through a real hosting controller rather than
    /// `ImageRenderer`: the thing this test guards against is drawn by
    /// `UITextField` itself, and `ImageRenderer` cannot flatten it — it
    /// substitutes an amber diagnostic rectangle for the control (see
    /// `renderBitmapInWindow`), which is both a hue the app never shows
    /// and a blank where the field's own drawing belongs.
    @MainActor
    func test_emptyUsernameBox_containsNoBluePixel() {
        guard let bitmap = renderBitmapInWindow(
            emptyBox(),
            size: CGSize(width: boxWidth, height: UsernameInputBox.height)
        ) else {
            return XCTFail("could not render UsernameInputBox in a window")
        }

        XCTAssertNil(
            firstOffPalettePixel(in: bitmap),
            "the empty username field must contain no hue outside navy/white/greys"
        )
    }

    /// AC 8: typing a value replaces the grey placeholder rather than
    /// layering the value over it.
    ///
    /// Asserted as a collapse, not a strict zero: a near-black glyph
    /// antialiased against white passes through colours close to `#8A8F98`
    /// at ~48% coverage, so a handful of edge pixels in the filled render
    /// can legitimately land in the same band. One character is typed, so
    /// any such pixels are a few rather than a field's worth.
    @MainActor
    func test_filledUsernameBox_noLongerRendersTheGreyPlaceholder() {
        guard let empty = renderBitmap(emptyBox()),
              let filled = renderBitmap(box(text: "x")) else {
            return XCTFail("ImageRenderer produced no image for UsernameInputBox")
        }

        let emptyGrey = empty.opaquePixelCount(matching: UsernameInputBox.placeholderColor, accuracy: 0.06)
        let filledGrey = filled.opaquePixelCount(matching: UsernameInputBox.placeholderColor, accuracy: 0.06)

        XCTAssertGreaterThan(emptyGrey, 5, "sanity: the empty field must show the placeholder")
        XCTAssertLessThan(
            filledGrey * 3,
            emptyGrey,
            "the placeholder is still being drawn behind the typed value (\(filledGrey) grey pixels vs \(emptyGrey))"
        )
    }

    func test_placeholderText_isDrawnCharacterForCharacter() {
        XCTAssertEqual(UsernameInputBox.placeholderText, "name@acmebank.com")
    }

    func test_fieldLabels_areDrawnCharacterForCharacter() {
        XCTAssertEqual(UsernameField.labelText, "Username")
        XCTAssertEqual(PasswordField.labelText, "Password")
    }

    // MARK: - The drawn eye icon (AC 2)

    func test_eyeOutline_spansTheIconHorizontally_withinItsBounds() {
        let rect = CGRect(x: 0, y: 0, width: 22, height: 22)
        let bounds = EyeOutlineShape().path(in: rect).boundingRect

        XCTAssertFalse(bounds.isEmpty)
        // The two curve endpoints sit at ±0.44 × side from the centre.
        XCTAssertEqual(bounds.width, rect.width * 0.88, accuracy: 1)
        XCTAssertGreaterThanOrEqual(bounds.minX, rect.minX - 0.5)
        XCTAssertLessThanOrEqual(bounds.maxX, rect.maxX + 0.5)
    }

    /// Asserted on the *rendered* icon rather than on `Path.boundingRect`,
    /// which may or may not include Bézier control points depending on the
    /// OS: the ink an eye puts on screen is wider than it is tall.
    @MainActor
    func test_renderedEyeIcon_isWiderThanItIsTall() {
        guard let bitmap = renderBitmap(EyeIconView(size: 22, isSlashed: false)),
              let ink = inkedBoundingBox(in: bitmap) else {
            return XCTFail("ImageRenderer produced no inked image for EyeIconView")
        }

        XCTAssertGreaterThan(ink.width, ink.height, "an eye is wider than it is tall")
        XCTAssertLessThanOrEqual(ink.width, 22)
        XCTAssertLessThanOrEqual(ink.height, 22)
    }

    func test_eyePupil_isASmallCircleAtTheCentreOfTheIcon() {
        let rect = CGRect(x: 0, y: 0, width: 22, height: 22)
        let pupil = EyePupilShape().path(in: rect).boundingRect

        XCTAssertFalse(pupil.isEmpty)
        XCTAssertTrue(
            rect.insetBy(dx: rect.width * 0.25, dy: rect.height * 0.25).contains(pupil),
            "the pupil must sit well inside the eye, not spill over its outline"
        )
        XCTAssertEqual(pupil.midX, rect.midX, accuracy: 0.5)
        XCTAssertEqual(pupil.midY, rect.midY, accuracy: 0.5)
    }

    func test_eyeSlash_crossesTheIconDiagonally() {
        let rect = CGRect(x: 0, y: 0, width: 22, height: 22)
        let slash = EyeSlashShape().path(in: rect).boundingRect

        XCTAssertFalse(slash.isEmpty)
        XCTAssertGreaterThan(slash.width, rect.width * 0.5)
        XCTAssertGreaterThan(slash.height, rect.height * 0.5)
    }

    func test_eyeStrokeColor_isTheTextSecondaryHex() {
        assertColorMatchesHex(EyeIconView.strokeColor, hexRed: 0x6B, hexGreen: 0x72, hexBlue: 0x80)
    }

    /// The icon must actually *change* when the password is revealed —
    /// otherwise the control gives no feedback about which state it is in.
    @MainActor
    func test_revealedEyeIcon_drawsMoreInkThanTheMaskedOne() {
        guard let masked = renderBitmap(EyeIconView(size: 22, isSlashed: false)),
              let revealed = renderBitmap(EyeIconView(size: 22, isSlashed: true)) else {
            return XCTFail("ImageRenderer produced no image for EyeIconView")
        }

        XCTAssertGreaterThan(
            inkedPixelCount(in: revealed),
            inkedPixelCount(in: masked),
            "the revealed state must add the slash across the eye"
        )
    }

    // MARK: - Keep me signed in (AC 9)

    func test_checkboxLabel_isDrawnCharacterForCharacter() {
        XCTAssertEqual(KeepSignedInCheckbox.labelText, "Keep me signed in")
    }

    /// Square, not a circle and not a platform `Toggle`: the rendered box
    /// is as wide as it is tall **and paints its corners**, which a round
    /// control would leave empty.
    @MainActor
    func test_checkedBox_isSquare_andPaintsItsCornersNavy() {
        guard let bitmap = renderBitmap(CheckboxBox(isOn: true)) else {
            return XCTFail("ImageRenderer produced no image for CheckboxBox")
        }

        XCTAssertEqual(bitmap.width, bitmap.height, "the box must be square")
        XCTAssertEqual(CGFloat(bitmap.width), CheckboxBox.side, accuracy: 1)

        // 2pt in from each corner: inside a 3pt-radius rounded square,
        // outside a circle of the same bounding box.
        assertPixel(bitmap.sample(atX: 2, y: 2), matches: CheckboxBox.checkedFill, "top-left corner")
        assertPixel(
            bitmap.sample(atX: bitmap.width - 3, y: bitmap.height - 3),
            matches: CheckboxBox.checkedFill,
            "bottom-right corner"
        )
    }

    @MainActor
    func test_checkedBox_drawsAWhiteTick_andTheUncheckedOneDoesNot() {
        guard let checked = renderBitmap(CheckboxBox(isOn: true)),
              let unchecked = renderBitmap(CheckboxBox(isOn: false)) else {
            return XCTFail("ImageRenderer produced no image for CheckboxBox")
        }

        // Checked: navy fill, so the only white on it is the tick.
        XCTAssertGreaterThan(
            checked.opaquePixelCount(matching: CheckboxBox.tickColor, accuracy: 0.02),
            0,
            "expected a white tick inside the navy box"
        )
        // Unchecked: white fill, no navy fill anywhere near the middle.
        let middle = unchecked.sample(atX: unchecked.width / 2, y: unchecked.height / 2)
        assertPixel(middle, matches: CheckboxBox.uncheckedFill, "unchecked box interior")
    }

    // MARK: - Sign in button (AC 3 / AC 6)

    func test_signInTitle_isDrawnCharacterForCharacter() {
        XCTAssertEqual(SignInButton.title, "Sign in")
    }

    func test_signInEnabledBackground_isTheNavyHex() {
        assertColorMatchesHex(
            SignInButtonStyle.enabledBackground,
            hexRed: 0x16,
            hexGreen: 0x22,
            hexBlue: 0x3C
        )
    }

    @MainActor
    func test_enabledButton_paintsFullStrengthNavy() {
        guard let bitmap = renderBitmap(button(isEnabled: true)) else {
            return XCTFail("ImageRenderer produced no image for SignInButton")
        }

        // Left of the centred label, well inside the 10pt corner radius.
        assertPixel(
            bitmap.sample(atX: 24, y: Int(SignInButtonStyle.height / 2)),
            matches: SignInButtonStyle.enabledBackground,
            "enabled button fill"
        )
    }

    /// AC 3: the disabled button is *dimmed navy* — lighter than the live
    /// button, still clearly darker than the page behind it, and never a
    /// different hue.
    ///
    /// The expected blend is asserted as an ordering rather than an exact
    /// value: whether the compositor blends in sRGB or linear space shifts
    /// the midpoint, but "between navy and the page background, on every
    /// channel" holds either way.
    @MainActor
    func test_disabledButton_isDimmedNavy_notAnotherColour() {
        guard let bitmap = renderBitmap(button(isEnabled: false)) else {
            return XCTFail("ImageRenderer produced no image for SignInButton")
        }

        let pixel = bitmap.sample(atX: 24, y: Int(SignInButtonStyle.height / 2))
        let navy = components(of: SignInButtonStyle.enabledBackground)
        let page = components(of: Palette.background)

        XCTAssertEqual(pixel.alpha, 1, accuracy: 0.02)

        for (name, actual, low, high) in [
            ("red", pixel.red, navy.red, page.red),
            ("green", pixel.green, navy.green, page.green),
            ("blue", pixel.blue, navy.blue, page.blue)
        ] {
            XCTAssertGreaterThan(actual, low - 0.02, "\(name): dimmed fill must be lighter than full navy")
            XCTAssertLessThan(actual, high + 0.02, "\(name): dimmed fill must not be lighter than the page")
        }

        // Dimmed, but still plainly a button: not washed out into the page.
        XCTAssertLessThan(
            pixel.red,
            page.red - 0.08,
            "the disabled button must still be visible against the background"
        )
        // And visibly different from the live button, which is the whole
        // point of "visibly dimmed".
        XCTAssertGreaterThan(
            pixel.red,
            navy.red + 0.08,
            "the disabled button must look different from the enabled one"
        )
    }

    @MainActor
    func test_disabledButton_containsNoOffPaletteHue() {
        guard let bitmap = renderBitmap(button(isEnabled: false)) else {
            return XCTFail("ImageRenderer produced no image for SignInButton")
        }

        XCTAssertNil(firstOffPalettePixel(in: bitmap))
    }

    // MARK: - Fixtures

    @MainActor
    private func emptyBox() -> some View {
        box(text: "")
    }

    @MainActor
    private func box(text: String) -> some View {
        UsernameInputBox(username: .constant(text))
            .frame(width: boxWidth)
    }

    @MainActor
    private func button(isEnabled: Bool) -> some View {
        SignInButton(isEnabled: isEnabled, action: {})
            .frame(width: boxWidth)
            .background(Palette.background)
    }
}

// MARK: - Shared pixel helpers

/// WCAG relative luminance, used to pin "the placeholder and a typed value
/// are obviously different" as a number rather than an opinion.
func relativeLuminance(of color: Color) -> CGFloat {
    let rgb = components(of: color)
    func channel(_ value: CGFloat) -> Double {
        let linear = Double(value)
        return linear <= 0.03928 ? linear / 12.92 : pow((linear + 0.055) / 1.055, 2.4)
    }
    let luminance = 0.2126 * channel(rgb.red)
        + 0.7152 * channel(rgb.green)
        + 0.0722 * channel(rgb.blue)
    return CGFloat(luminance)
}

/// Pixels with meaningful coverage — used to compare "how much ink" two
/// states of the same vector icon put on screen.
func inkedPixelCount(in bitmap: RenderedBitmap) -> Int {
    var count = 0
    for y in 0..<bitmap.height {
        for x in 0..<bitmap.width where bitmap.sample(atX: x, y: y).alpha > 0.5 {
            count += 1
        }
    }
    return count
}

/// The box the inked pixels of a transparent-background render occupy, or
/// `nil` when nothing was drawn.
func inkedBoundingBox(in bitmap: RenderedBitmap) -> CGRect? {
    var minX = bitmap.width
    var minY = bitmap.height
    var maxX = -1
    var maxY = -1

    for y in 0..<bitmap.height {
        for x in 0..<bitmap.width where bitmap.sample(atX: x, y: y).alpha > 0.5 {
            minX = min(minX, x)
            minY = min(minY, y)
            maxX = max(maxX, x)
            maxY = max(maxY, y)
        }
    }

    guard maxX >= minX, maxY >= minY else { return nil }
    return CGRect(
        x: CGFloat(minX),
        y: CGFloat(minY),
        width: CGFloat(maxX - minX + 1),
        height: CGFloat(maxY - minY + 1)
    )
}

/// The first pixel leaning toward a hue no §4 palette token has (AC 11).
///
/// The §4 palette is navy, white and greys, so every legitimate pixel —
/// including every antialiased blend between tokens — sits within a narrow
/// band of neutral: navy is the most saturated of them at blue − red =
/// 0.149. A system-accent blue (`#007AFF`, blue − red = 1.0), a red error
/// tint or a green tick would all land far outside it.
///
/// Returns a human-readable description of the offender, or `nil` when the
/// whole bitmap is on-palette.
func firstOffPalettePixel(in bitmap: RenderedBitmap, sampleEvery step: Int = 1) -> String? {
    var y = 0
    while y < bitmap.height {
        var x = 0
        while x < bitmap.width {
            let pixel = bitmap.sample(atX: x, y: y)
            if pixel.alpha > 0.5 {
                if pixel.blue - pixel.red > 0.22 {
                    return "blue-dominant pixel at (\(x), \(y)): \(pixel.red) \(pixel.green) \(pixel.blue)"
                }
                if pixel.red - max(pixel.green, pixel.blue) > 0.08 {
                    return "red-dominant pixel at (\(x), \(y)): \(pixel.red) \(pixel.green) \(pixel.blue)"
                }
                if pixel.green - max(pixel.red, pixel.blue) > 0.08 {
                    return "green-dominant pixel at (\(x), \(y)): \(pixel.red) \(pixel.green) \(pixel.blue)"
                }
            }
            x += step
        }
        y += step
    }
    return nil
}
