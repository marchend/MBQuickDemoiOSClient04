import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Verifies the Okta mark's vector geometry (a center dot ringed by eight
/// petals) at the sizes used by the chrome strip and a later Login
/// footer, and that its colors resolve to the project's named `Palette`
/// tokens rather than any raw literal.
final class OktaMarkViewTests: XCTestCase {
    private let chromeStripSize: CGFloat = 16
    private let footerSize: CGFloat = 48

    // MARK: - Geometry

    func test_centerShape_isNonEmpty_atChromeStripSize() {
        assertCenterShapeNonEmpty(forSize: chromeStripSize)
    }

    func test_centerShape_isNonEmpty_atFooterSize() {
        assertCenterShapeNonEmpty(forSize: footerSize)
    }

    func test_petalsShape_hasEightPetals_atChromeStripSize() {
        assertEightPetals(forSize: chromeStripSize)
    }

    func test_petalsShape_hasEightPetals_atFooterSize() {
        assertEightPetals(forSize: footerSize)
    }

    func test_petalsShape_geometryScalesWithSize() {
        let smallBounds = OktaMarkPetalsShape()
            .path(in: CGRect(x: 0, y: 0, width: chromeStripSize, height: chromeStripSize))
            .boundingRect
        let largeBounds = OktaMarkPetalsShape()
            .path(in: CGRect(x: 0, y: 0, width: footerSize, height: footerSize))
            .boundingRect

        XCTAssertFalse(smallBounds.isEmpty)
        XCTAssertFalse(largeBounds.isEmpty)
        XCTAssertGreaterThan(largeBounds.width, smallBounds.width)
        XCTAssertGreaterThan(largeBounds.height, smallBounds.height)
    }

    private func assertCenterShapeNonEmpty(forSize size: CGFloat, file: StaticString = #filePath, line: UInt = #line) {
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        let bounds = OktaMarkCenterShape().path(in: rect).boundingRect

        XCTAssertFalse(bounds.isEmpty, file: file, line: line)
        XCTAssertLessThanOrEqual(bounds.width, size, file: file, line: line)
        XCTAssertLessThanOrEqual(bounds.height, size, file: file, line: line)
    }

    private func assertEightPetals(forSize size: CGFloat, file: StaticString = #filePath, line: UInt = #line) {
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        let path = OktaMarkPetalsShape().path(in: rect)

        var moveCount = 0
        path.forEach { element in
            if case .move = element {
                moveCount += 1
            }
        }

        XCTAssertEqual(moveCount, 8, "expected 8 petal subpaths", file: file, line: line)
        XCTAssertFalse(path.boundingRect.isEmpty, file: file, line: line)
    }

    // MARK: - Palette tokens

    // Previously these compared each constant to the token it is defined
    // from (`centerColor` *is* `Palette.navy`), which could never fail.
    // Pin the hex instead, then prove `body` actually uses them.

    func test_centerColor_isTheNavyHex() {
        assertColorMatchesHex(OktaMarkView.centerColor, hexRed: 0x16, hexGreen: 0x22, hexBlue: 0x3C)
    }

    func test_petalColor_isTheTextSecondaryHex() {
        assertColorMatchesHex(OktaMarkView.petalColor, hexRed: 0x6B, hexGreen: 0x72, hexBlue: 0x80)
    }

    // MARK: - Rendered body

    @MainActor
    func test_renderedBody_drawsCenterDotInNavy_andPetalsInTextSecondary() {
        guard let bitmap = renderBitmap(OktaMarkView(size: footerSize)) else {
            return XCTFail("ImageRenderer produced no image for OktaMarkView")
        }

        // Center dot: radius ≈ 0.42 × 24pt about the middle of a 48pt box.
        let center = bitmap.sample(atX: Int(footerSize / 2), y: Int(footerSize / 2))
        assertPixel(center, matches: OktaMarkView.centerColor, "center dot")

        // Topmost petal: centered 0.78 × 24 ≈ 18.7pt above the middle,
        // radius ≈ 3.8pt, so (24, 5) sits well inside it.
        let topPetal = bitmap.sample(atX: Int(footerSize / 2), y: 5)
        assertPixel(topPetal, matches: OktaMarkView.petalColor, "top petal")
    }
}
