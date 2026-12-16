import SwiftUI

/// The small checkmark tick inside the Okta pill, drawn as a vector
/// shape (two connected line segments) rather than an SF Symbol —
/// consistent with this project's "no image assets / no SF Symbol whose
/// metrics drift by OS version" rule (see `PadlockView`). Rendered in
/// `Palette.pillTickGreen` — the only non-navy/white/grey pixel the
/// Landing screen shows (brief §4.2 AC).
struct PillTickShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.38, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}

/// The navy signed-in card (brief §4.2): circular initials avatar, full
/// name, phone, and an "Authenticated via Okta · Customer <id>" pill with
/// a green tick. Every rendered value comes from `Customer` (the
/// generated `GET /api/home` type) via its Landing-display extension
/// (`fullName`/`initials`/`oktaPillText` in `CustomerDisplay.swift`) —
/// never a literal here.
struct SignedInCardView: View {
    let customer: Customer

    static let backgroundColor = Palette.navy
    static let avatarBackgroundColor = Palette.surface
    static let avatarTextColor = Palette.navy
    /// Name, phone and pill text all render in the same white token —
    /// deliberately full-opacity (never `.opacity(...)`), so the only
    /// colors this card ever paints are navy, white and the tick's green.
    static let foregroundColor = Palette.surface
    static let tickColor = Palette.pillTickGreen
    static let pillBorderColor = Palette.surface

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Self.avatarBackgroundColor)
                Text(customer.initials)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Self.avatarTextColor)
            }
            .frame(width: 56, height: 56)

            Text(customer.fullName)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Self.foregroundColor)

            Text(customer.phoneNumber)
                .font(.system(size: 15))
                .foregroundColor(Self.foregroundColor)

            HStack(spacing: 6) {
                PillTickShape()
                    .stroke(Self.tickColor, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .frame(width: 12, height: 12)
                Text(customer.oktaPillText)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Self.foregroundColor)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .overlay(Capsule().stroke(Self.pillBorderColor, lineWidth: 1))
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Self.backgroundColor)
        .cornerRadius(16)
    }
}

#Preview {
    SignedInCardView(customer: HomeResponse.landingFixture.customer)
        .padding()
        .background(Palette.background)
}
