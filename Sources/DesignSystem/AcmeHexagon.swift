import SwiftUI

/// Regular, pointy-top hexagon inscribed in its bounding rect. Pure vector
/// geometry — six straight edges, no curves — so it renders crisply at any
/// size with no bitmap involved.
struct AcmeHexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2

        var path = Path()
        for index in 0..<6 {
            // Start at the top vertex (-90°) and go clockwise every 60°.
            let angle = Angle.degrees(Double(index) * 60 - 90)
            let point = CGPoint(
                x: center.x + radius * CGFloat(cos(angle.radians)),
                y: center.y + radius * CGFloat(sin(angle.radians))
            )
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

/// The Acme Bank brand mark: a navy hexagon with a centered white "A",
/// drawn entirely from vector primitives (brief §6 / docs/bootstrap.md
/// "Palette" — no image assets of any kind). `size` parameterizes the
/// whole mark so this single implementation serves both the Login
/// screen's large mark and the Landing brand bar's small mark — never two
/// separate per-screen implementations.
struct AcmeHexagonView: View {
    let size: CGFloat

    /// Exposed as named constants (rather than inlined) so unit tests can
    /// assert the exact palette tokens in use without any raw-literal
    /// drift between this view and its tests.
    static let fillColor = Palette.navy
    static let glyphColor = Palette.surface

    var body: some View {
        ZStack {
            AcmeHexagonShape()
                .fill(Self.fillColor)
            Text("A")
                .font(.system(size: size * 0.5, weight: .bold, design: .rounded))
                .foregroundColor(Self.glyphColor)
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    HStack(spacing: 24) {
        AcmeHexagonView(size: 96) // Login size
        AcmeHexagonView(size: 32) // Landing brand-bar size
    }
    .padding()
    .background(Palette.background)
}
