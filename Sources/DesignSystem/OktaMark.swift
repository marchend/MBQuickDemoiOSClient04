import SwiftUI

/// The small navy dot at the center of the drawn Okta mark. A single
/// circle, vector-only — never a bitmap.
struct OktaMarkCenterShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let centerRadius = outerRadius * 0.42

        var path = Path()
        path.addEllipse(in: CGRect(
            x: center.x - centerRadius,
            y: center.y - centerRadius,
            width: centerRadius * 2,
            height: centerRadius * 2
        ))
        return path
    }
}

/// The eight small circles ("petals") surrounding the center dot, evenly
/// spaced around the ring.
///
/// **Approximation — no reference supplied.** Nothing in the ticket or
/// docs/bootstrap.md specifies this mark's geometry; both say only "the
/// Okta mark" / "the Okta glyph drawn as a vector shape", and no design
/// asset, SVG or §4.1 figure was provided. The dot-ringed-by-petals
/// silhouette below is therefore this component's own interpretation of a
/// recognisable identity-badge shape, **not** a traced reproduction of the
/// real Okta logo (which is a circular ring, not a sunburst). If a
/// reference ever lands, replace the geometry here — and update
/// `OktaMarkViewTests.assertEightPetals`, which pins the petal count at 8.
///
/// Vector-only regardless: eight `addEllipse` calls, no bitmap, no SF Symbol.
struct OktaMarkPetalsShape: Shape {
    private static let petalCount = 8

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let petalRadius = outerRadius * 0.16
        let petalDistance = outerRadius * 0.78

        var path = Path()
        for index in 0..<Self.petalCount {
            let angle = Angle.degrees(Double(index) * (360.0 / Double(Self.petalCount)) - 90)
            let petalCenter = CGPoint(
                x: center.x + petalDistance * CGFloat(cos(angle.radians)),
                y: center.y + petalDistance * CGFloat(sin(angle.radians))
            )
            path.addEllipse(in: CGRect(
                x: petalCenter.x - petalRadius,
                y: petalCenter.y - petalRadius,
                width: petalRadius * 2,
                height: petalRadius * 2
            ))
        }
        return path
    }
}

/// A drawn stand-in for the Okta mark: a center dot ringed by eight
/// petals, entirely vector `Path` geometry — never an image, never an
/// `okta-swift`/SDK asset. `size`-parameterized so one implementation
/// serves both the browser-chrome strip's small mark and a later Login
/// footer's mark.
///
/// The silhouette is an approximation with no supplied design reference —
/// see `OktaMarkPetalsShape` before changing or relying on it.
///
/// This is purely a drawn decoration: per docs/bootstrap.md "The one
/// thing to get right before writing any code", every appearance of
/// "Okta" in this app is a label or vector shape our own code draws —
/// never a real identity-provider integration.
struct OktaMarkView: View {
    let size: CGFloat

    /// Exposed as named constants so unit tests can assert the exact
    /// palette tokens in use without any raw-literal drift.
    static let centerColor = Palette.navy
    static let petalColor = Palette.textSecondary

    var body: some View {
        ZStack {
            OktaMarkPetalsShape()
                .fill(Self.petalColor)
            OktaMarkCenterShape()
                .fill(Self.centerColor)
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    HStack(spacing: 24) {
        OktaMarkView(size: 16) // chrome-strip size
        OktaMarkView(size: 48) // Login footer size
    }
    .padding()
    .background(Palette.background)
}
