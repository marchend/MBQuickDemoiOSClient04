import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Shared helpers for tests that need to assert what a SwiftUI view
/// actually *renders*, rather than what constants it declares.
///
/// Comparing `SomeView.fillColor` to `Palette.navy` when `fillColor` is
/// *defined* as `Palette.navy` is a tautology: it cannot fail, and it says
/// nothing about `body`, which could be `.fill(Color.red)` and still pass.
/// Rendering the real view to a bitmap and sampling a pixel closes both
/// gaps — the assertion fails if the token is repointed *or* if `body`
/// stops using it.
///
/// `ImageRenderer` (iOS 16+, our deployment target) renders offscreen with
/// no `UIWindow` and no safe-area insets, so pixel coordinates are
/// deterministic: (0, 0) is the top-left of the view's own bounds.

/// A 1x RGBA bitmap of a rendered SwiftUI view.
struct RenderedBitmap {
    let width: Int
    let height: Int
    /// Row-major RGBA, 8 bits per component, alpha premultiplied last.
    private let pixels: [UInt8]

    /// sRGB components at a pixel, each 0...1, un-premultiplied.
    struct Sample {
        let red: CGFloat
        let green: CGFloat
        let blue: CGFloat
        let alpha: CGFloat
    }

    init(cgImage: CGImage) {
        let pixelWidth = cgImage.width
        let pixelHeight = cgImage.height

        var buffer = [UInt8](repeating: 0, count: pixelWidth * pixelHeight * 4)
        buffer.withUnsafeMutableBytes { raw in
            let context = CGContext(
                data: raw.baseAddress,
                width: pixelWidth,
                height: pixelHeight,
                bitsPerComponent: 8,
                bytesPerRow: pixelWidth * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
            context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: pixelWidth, height: pixelHeight))
        }

        width = pixelWidth
        height = pixelHeight
        pixels = buffer
    }

    func sample(atX x: Int, y: Int) -> Sample {
        guard x >= 0, y >= 0, x < width, y < height else {
            return Sample(red: 0, green: 0, blue: 0, alpha: 0)
        }
        let offset = (y * width + x) * 4
        let alpha = CGFloat(pixels[offset + 3]) / 255
        guard alpha > 0 else {
            return Sample(red: 0, green: 0, blue: 0, alpha: 0)
        }
        // Stored premultiplied; divide back out so the components compare
        // directly against the palette token's own components.
        return Sample(
            red: CGFloat(pixels[offset]) / 255 / alpha,
            green: CGFloat(pixels[offset + 1]) / 255 / alpha,
            blue: CGFloat(pixels[offset + 2]) / 255 / alpha,
            alpha: alpha
        )
    }

    /// The opaque pixel with the largest RGB spread (max component −
    /// min component), together with that spread.
    ///
    /// Every colour this app is allowed to paint outside the pill's tick
    /// is navy, white or a grey: `navy #16223C` has the widest spread at
    /// ~0.15, and every antialiased blend *between* two of those tokens
    /// is narrower still. Anything chromatic — a `.foregroundColor(.red)`
    /// on a negative balance, or `pillTickGreen #6FCF97` (spread ~0.38)
    /// leaking somewhere it does not belong — sits far above that.
    ///
    /// This is how "money is never coloured" (docs/bootstrap.md
    /// "Palette", AC9/AC10) can be asserted against a *rendered* `body`
    /// rather than against a constant that is defined from the token it
    /// is compared to.
    func mostChromaticOpaquePixel() -> (x: Int, y: Int, sample: Sample, chroma: CGFloat)? {
        var worst: (x: Int, y: Int, sample: Sample, chroma: CGFloat)?
        for y in 0..<height {
            for x in 0..<width {
                let pixel = sample(atX: x, y: y)
                guard pixel.alpha > 0.99 else { continue }
                let chroma = max(pixel.red, pixel.green, pixel.blue)
                    - min(pixel.red, pixel.green, pixel.blue)
                if chroma > (worst?.chroma ?? -1) {
                    worst = (x, y, pixel, chroma)
                }
            }
        }
        return worst
    }

    /// How many fully-opaque pixels match `color` within `accuracy`.
    func opaquePixelCount(matching color: Color, accuracy: CGFloat) -> Int {
        let expected = components(of: color)
        var count = 0
        for y in 0..<height {
            for x in 0..<width {
                let pixel = sample(atX: x, y: y)
                guard pixel.alpha > 0.99 else { continue }
                if abs(pixel.red - expected.red) <= accuracy,
                   abs(pixel.green - expected.green) <= accuracy,
                   abs(pixel.blue - expected.blue) <= accuracy {
                    count += 1
                }
            }
        }
        return count
    }
}

/// Renders a SwiftUI view offscreen at 1x. Returns `nil` only if
/// `ImageRenderer` could not produce an image at all.
@MainActor
func renderBitmap(_ view: some View) -> RenderedBitmap? {
    let renderer = ImageRenderer(content: view)
    renderer.scale = 1
    guard let cgImage = renderer.cgImage else { return nil }
    return RenderedBitmap(cgImage: cgImage)
}

/// Renders a SwiftUI view at 1x through a real `UIHostingController` in a
/// `UIWindow`, so UIKit-backed controls draw themselves.
///
/// `ImageRenderer` cannot flatten a `TextField` / `SecureField`: it logs
/// `Unable to render flattened version of
/// PlatformViewRepresentableAdaptor<PlatformTextFieldAdaptor>` and paints
/// an amber diagnostic rectangle (#FFCC00) in the control's place — a
/// colour the app itself never draws, and, worse, a blank where the
/// field's *own* drawing should be. A palette audit run over that bitmap
/// is doubly wrong: it reports a hue the device never shows, and it could
/// never have caught the regression it exists for (a system-tinted
/// placeholder or caret drawn by `UITextField` on iOS 26), because no
/// UIKit drawing reaches the image at all.
///
/// Going through a hosting controller renders the real view hierarchy, so
/// what is sampled is what the device draws. `layer.render(in:)` rather
/// than `drawHierarchy(in:afterScreenUpdates:)`: it does not depend on the
/// window ever becoming visible on screen, which keeps the result the same
/// on every machine instead of occasionally blank.
///
/// **The safe area is zeroed here**, so pixel coordinates are deterministic
/// — (0, 0) is the top-left of the view's own bounds, the same contract
/// `ImageRenderer` gives — but that also means this helper cannot, on its
/// own, say anything about how a view behaves *under* a real status-bar
/// inset. A test that needs the device's geometry must re-introduce the
/// inset explicitly (`.safeAreaInset(edge: .top) { Color.clear.frame(...) }`),
/// the way `LoginViewTests.test_chromeStripBar_reachesTheTopEdge_underAStatusBarInset`
/// does; otherwise "reaches the top edge" is only true of the harness.
@MainActor
func renderBitmapInWindow(
    _ view: some View,
    size: CGSize,
    file: StaticString = #filePath,
    line: UInt = #line
) -> RenderedBitmap? {
    let host = UIHostingController(rootView: view.frame(width: size.width, height: size.height))
    // Without this the hosted view inherits whatever safe-area insets the
    // simulator device has, so a screen that pins content to its top edge
    // would be sampled 47-59pt too high on one device and not another.
    //
    // `safeAreaRegions` is 16.4+ while the deployment target is 16.0, so
    // the older path fails loudly rather than silently sampling rows that
    // are shifted by the inset — a quietly wrong pixel assertion is worse
    // than a red one that names the cause.
    guard #available(iOS 16.4, *) else {
        XCTFail(
            """
            renderBitmapInWindow needs iOS 16.4+ to zero the hosting \
            controller's safe area; on this simulator every pixel \
            coordinate would be shifted by the device's safe-area inset. \
            Run the suite on a 16.4+ simulator.
            """,
            file: file,
            line: line
        )
        return nil
    }
    host.safeAreaRegions = []
    host.view.frame = CGRect(origin: .zero, size: size)
    host.view.backgroundColor = .clear

    let window = UIWindow(frame: CGRect(origin: .zero, size: size))
    window.backgroundColor = .clear
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }

    host.view.setNeedsLayout()
    host.view.layoutIfNeeded()
    CATransaction.flush()

    let format = UIGraphicsImageRendererFormat.preferred()
    format.scale = 1
    format.opaque = false

    let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
        host.view.layer.render(in: context.cgContext)
    }
    guard let cgImage = image.cgImage else { return nil }
    return RenderedBitmap(cgImage: cgImage)
}

/// The first row, scanning down column `x`, whose pixel matches `color`.
///
/// Turns "the top edge is not white" into "the white bar starts at y=59",
/// which is the difference between a failure you can act on and one you
/// have to re-derive by hand.
func firstRow(
    matching color: Color,
    atX x: Int,
    in bitmap: RenderedBitmap,
    accuracy: CGFloat = 0.02
) -> Int? {
    let expected = components(of: color)
    for y in 0..<bitmap.height {
        let pixel = bitmap.sample(atX: x, y: y)
        guard pixel.alpha > 0.99 else { continue }
        if abs(pixel.red - expected.red) <= accuracy,
           abs(pixel.green - expected.green) <= accuracy,
           abs(pixel.blue - expected.blue) <= accuracy {
            return y
        }
    }
    return nil
}

/// The 8 brief-mandated palette tokens (docs/bootstrap.md "Palette",
/// pinned to their hexes by `Tests/PaletteTests.swift`) — the only
/// colours anything in this app may render. Shared so no test file keeps
/// a second copy that can drift from this one.
let allowedPaletteTokens: [(name: String, color: Color)] = [
    ("navy", Palette.navy),
    ("background", Palette.background),
    ("surface", Palette.surface),
    ("textPrimary", Palette.textPrimary),
    ("textSecondary", Palette.textSecondary),
    ("border", Palette.border),
    ("placeholderGrey", Palette.placeholderGrey),
    ("pillTickGreen", Palette.pillTickGreen),
]

/// The widest RGB spread any navy/white/grey token or antialiased blend
/// between two of them can produce (`navy` itself, ~0.15), plus margin.
/// A rendered pixel above this is chromatic: it cannot have come from the
/// greyscale half of the palette. See `mostChromaticOpaquePixel()`.
let maxGreyscalePaletteChroma: CGFloat = 0.25

/// sRGB components of a `Color`, via `UIColor`.
func components(of color: Color) -> (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return (red, green, blue, alpha)
}

/// Pins a colour to an explicit hex value, the way `PaletteTests` does.
/// Unlike comparing a constant to the token it is defined from, this fails
/// if the constant is repointed at a different token.
func assertColorMatchesHex(
    _ color: Color,
    hexRed: Int,
    hexGreen: Int,
    hexBlue: Int,
    accuracy: CGFloat = 0.01,
    file: StaticString = #filePath,
    line: UInt = #line
) {
    let actual = components(of: color)
    XCTAssertEqual(actual.red, CGFloat(hexRed) / 255, accuracy: accuracy, "red", file: file, line: line)
    XCTAssertEqual(actual.green, CGFloat(hexGreen) / 255, accuracy: accuracy, "green", file: file, line: line)
    XCTAssertEqual(actual.blue, CGFloat(hexBlue) / 255, accuracy: accuracy, "blue", file: file, line: line)
}

/// Asserts a rendered pixel is opaque and matches `expected`.
func assertPixel(
    _ pixel: RenderedBitmap.Sample,
    matches expected: Color,
    accuracy: CGFloat = 0.02,
    _ message: String = "",
    file: StaticString = #filePath,
    line: UInt = #line
) {
    let want = components(of: expected)
    XCTAssertEqual(pixel.alpha, 1, accuracy: 0.02, "alpha — \(message)", file: file, line: line)
    XCTAssertEqual(pixel.red, want.red, accuracy: accuracy, "red — \(message)", file: file, line: line)
    XCTAssertEqual(pixel.green, want.green, accuracy: accuracy, "green — \(message)", file: file, line: line)
    XCTAssertEqual(pixel.blue, want.blue, accuracy: accuracy, "blue — \(message)", file: file, line: line)
}
