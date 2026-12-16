import Foundation
import SwiftUI

extension Color {
    /// Creates a `Color` from a 6-digit (`RRGGBB`) or 8-digit (`RRGGBBAA`)
    /// hex string, with or without a leading `#`. Every Acme Bank palette
    /// token is defined from an explicit value this way — never an
    /// inherited platform default.
    init(hex: String) {
        var sanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if sanitized.hasPrefix("#") {
            sanitized.removeFirst()
        }

        var value: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&value)

        let red: Double
        let green: Double
        let blue: Double
        let alpha: Double
        if sanitized.count == 8 {
            red = Double((value & 0xFF00_0000) >> 24) / 255
            green = Double((value & 0x00FF_0000) >> 16) / 255
            blue = Double((value & 0x0000_FF00) >> 8) / 255
            alpha = Double(value & 0x0000_00FF) / 255
        } else {
            red = Double((value & 0xFF0000) >> 16) / 255
            green = Double((value & 0x00FF00) >> 8) / 255
            blue = Double(value & 0x0000FF) / 255
            alpha = 1
        }

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

/// Acme Bank's fixed palette (brief §6 / docs/bootstrap.md "Palette").
/// Navy, white and greys only, plus one soft green reserved solely for the
/// tick mark in the Landing screen's pill. Money is never coloured — a
/// negative balance and a positive one render in the same near-black
/// `textPrimary`.
///
/// Every value below is set explicitly; no view in this app may use a raw
/// colour literal or fall back to a platform default (e.g. the default
/// placeholder tint, which renders blue on iOS 26 and reads as filled-in).
enum Palette {
    static let navy = Color(hex: "#16223C")
    static let background = Color(hex: "#F3F4F6")
    static let surface = Color(hex: "#FFFFFF")
    static let textPrimary = Color(hex: "#111827")
    static let textSecondary = Color(hex: "#6B7280")
    static let border = Color(hex: "#E5E7EB")
    static let placeholderGrey = Color(hex: "#8A8F98")
    static let pillTickGreen = Color(hex: "#6FCF97")
}
