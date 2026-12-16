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

    func test_centerColor_isNavyToken() {
        assertColorsEqual(OktaMarkView.centerColor, Palette.navy)
    }

    func test_petalColor_isTextSecondaryToken() {
        assertColorsEqual(OktaMarkView.petalColor, Palette.textSecondary)
    }

    private func assertColorsEqual(_ lhs: Color, _ rhs: Color, file: StaticString = #filePath, line: UInt = #line) {
        var lRed: CGFloat = 0, lGreen: CGFloat = 0, lBlue: CGFloat = 0, lAlpha: CGFloat = 0
        var rRed: CGFloat = 0, rGreen: CGFloat = 0, rBlue: CGFloat = 0, rAlpha: CGFloat = 0
        UIColor(lhs).getRed(&lRed, green: &lGreen, blue: &lBlue, alpha: &lAlpha)
        UIColor(rhs).getRed(&rRed, green: &rGreen, blue: &rBlue, alpha: &rAlpha)

        let accuracy: CGFloat = 0.01
        XCTAssertEqual(lRed, rRed, accuracy: accuracy, "red", file: file, line: line)
        XCTAssertEqual(lGreen, rGreen, accuracy: accuracy, "green", file: file, line: line)
        XCTAssertEqual(lBlue, rBlue, accuracy: accuracy, "blue", file: file, line: line)
    }
}
