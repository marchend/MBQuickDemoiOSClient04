import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Verifies each of the 8 brief-mandated palette tokens resolves to its
/// expected explicit RGB value. Component-wise comparison with a small
/// tolerance — never exact/`UIColor` equality — because a `Color` built
/// from `Double` components round-trips through `UIColor` with tiny
/// floating-point rounding, not bit-identical values.
final class PaletteTests: XCTestCase {
    /// ~1/255 plus headroom for colour-space round-tripping.
    private let accuracy: CGFloat = 0.01

    private func assertColor(
        _ color: Color,
        hexRed: Int,
        hexGreen: Int,
        hexBlue: Int,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        XCTAssertEqual(red, CGFloat(hexRed) / 255, accuracy: accuracy, "red", file: file, line: line)
        XCTAssertEqual(green, CGFloat(hexGreen) / 255, accuracy: accuracy, "green", file: file, line: line)
        XCTAssertEqual(blue, CGFloat(hexBlue) / 255, accuracy: accuracy, "blue", file: file, line: line)
    }

    func test_navy() {
        assertColor(Palette.navy, hexRed: 0x16, hexGreen: 0x22, hexBlue: 0x3C)
    }

    func test_background() {
        assertColor(Palette.background, hexRed: 0xF3, hexGreen: 0xF4, hexBlue: 0xF6)
    }

    func test_surface() {
        assertColor(Palette.surface, hexRed: 0xFF, hexGreen: 0xFF, hexBlue: 0xFF)
    }

    func test_textPrimary() {
        assertColor(Palette.textPrimary, hexRed: 0x11, hexGreen: 0x18, hexBlue: 0x27)
    }

    func test_textSecondary() {
        assertColor(Palette.textSecondary, hexRed: 0x6B, hexGreen: 0x72, hexBlue: 0x80)
    }

    func test_border() {
        assertColor(Palette.border, hexRed: 0xE5, hexGreen: 0xE7, hexBlue: 0xEB)
    }

    func test_placeholderGrey() {
        assertColor(Palette.placeholderGrey, hexRed: 0x8A, hexGreen: 0x8F, hexBlue: 0x98)
    }

    func test_pillTickGreen() {
        assertColor(Palette.pillTickGreen, hexRed: 0x6F, hexGreen: 0xCF, hexBlue: 0x97)
    }
}
