import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Verifies the hexagon mark's geometry (six vertices, at both the Login
/// size and the smaller Landing brand-bar size) and that its colors
/// resolve to the project's named `Palette` tokens rather than any raw
/// literal.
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

    func test_fillColor_isNavyToken() {
        assertColorsEqual(AcmeHexagonView.fillColor, Palette.navy)
    }

    func test_glyphColor_isSurfaceToken() {
        assertColorsEqual(AcmeHexagonView.glyphColor, Palette.surface)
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
