import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Verifies the hexagon mark's geometry (six vertices, at both the Login
/// size and the smaller Landing brand-bar size) and that the colors it
/// actually *renders* are the project's named `Palette` tokens rather than
/// any raw literal — the constants are pinned to explicit hex, and the
/// rendered bitmap is sampled so `body` cannot drift away from them.
final class AcmeHexagonViewTests: XCTestCase {
    private let loginSize: CGFloat = 96
    private let brandBarSize: CGFloat = 32

    // MARK: - Geometry

    func test_hexagonShape_hasSixVertices_atLoginSize() {
        assertSixVertices(forSize: loginSize)
    }

    func test_hexagonShape_hasSixVertices_atBrandBarSize() {
        assertSixVertices(forSize: brandBarSize)
    }

    func test_hexagonShape_isNonEmpty_andFitsWithinItsBoundingRect() {
        let rect = CGRect(x: 0, y: 0, width: loginSize, height: loginSize)
        let path = AcmeHexagonShape().path(in: rect)
        let bounds = path.boundingRect

        XCTAssertFalse(bounds.isEmpty)
        XCTAssertLessThanOrEqual(bounds.width, loginSize)
        XCTAssertLessThanOrEqual(bounds.height, loginSize)
        // The hexagon should fill a meaningful portion of its bounding
        // box, not be degenerate.
        XCTAssertGreaterThan(bounds.width, loginSize * 0.5)
        XCTAssertGreaterThan(bounds.height, loginSize * 0.5)
    }

    private func assertSixVertices(forSize size: CGFloat, file: StaticString = #filePath, line: UInt = #line) {
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        let path = AcmeHexagonShape().path(in: rect)

        var vertices: [CGPoint] = []
        path.forEach { element in
            switch element {
            case .move(let to), .line(let to):
                vertices.append(to)
            default:
                break
            }
        }

        XCTAssertEqual(vertices.count, 6, "expected 6 vertices", file: file, line: line)
    }

    // MARK: - Palette tokens

    // `assertColorsEqual(AcmeHexagonView.fillColor, Palette.navy)` was a
    // tautology — `fillColor` is *defined* as `Palette.navy`, so it compared
    // the token to itself and could never fail. These pin the expected hex
    // instead (so repointing a constant at another token fails), and the
    // rendered-body tests below tie `body` to the constants.

    func test_fillColor_isTheNavyHex() {
        assertColorMatchesHex(AcmeHexagonView.fillColor, hexRed: 0x16, hexGreen: 0x22, hexBlue: 0x3C)
    }

    func test_glyphColor_isTheSurfaceHex() {
        assertColorMatchesHex(AcmeHexagonView.glyphColor, hexRed: 0xFF, hexGreen: 0xFF, hexBlue: 0xFF)
    }

    // MARK: - Rendered body

    /// Fails if `body` stops filling with `fillColor` (e.g. someone writes
    /// `.fill(Color.red)`) — the gap the constant-only assertions left open.
    @MainActor
    func test_renderedBody_fillsTheHexagonWithTheNavyToken() {
        guard let bitmap = renderBitmap(AcmeHexagonView(size: loginSize)) else {
            return XCTFail("ImageRenderer produced no image for AcmeHexagonView")
        }

        // At y = 16 the pointy-top hexagon spans x ≈ 23...73 of a 96pt
        // bounding box, and the centered "A" glyph does not reach that high,
        // so this pixel is pure fill.
        let pixel = bitmap.sample(atX: Int(loginSize / 2), y: 16)
        assertPixel(pixel, matches: AcmeHexagonView.fillColor, "hexagon fill")
    }

    /// Fails if `body` stops drawing the glyph in `glyphColor`.
    @MainActor
    func test_renderedBody_drawsTheGlyphInTheSurfaceToken() {
        guard let bitmap = renderBitmap(AcmeHexagonView(size: loginSize)) else {
            return XCTFail("ImageRenderer produced no image for AcmeHexagonView")
        }

        let glyphPixels = bitmap.opaquePixelCount(matching: AcmeHexagonView.glyphColor, accuracy: 0.02)
        XCTAssertGreaterThan(
            glyphPixels,
            0,
            "expected the bold \"A\" to render in the surface token somewhere inside the navy hexagon"
        )
    }
}
