import SwiftUI

/// The tick drawn inside the checked box: two straight segments, vector
/// only, so its weight does not shift with the OS version.
struct CheckmarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)

        var path = Path()
        path.move(to: CGPoint(x: rect.midX - side * 0.26, y: rect.midY + side * 0.02))
        path.addLine(to: CGPoint(x: rect.midX - side * 0.08, y: rect.midY + side * 0.20))
        path.addLine(to: CGPoint(x: rect.midX + side * 0.28, y: rect.midY - side * 0.20))
        return path
    }
}

/// The box itself — **square** (brief §4.1 / AC 9), never a circle or a
/// platform `Toggle`, whose switch shape and accent colour are both OS
/// defaults.
///
/// Rendered on its own (not nested in the labelled row) so the unit tests
/// can sample its corner pixels: a square box paints its corners, a circle
/// would not.
struct CheckboxBox: View {
    let isOn: Bool

    static let side: CGFloat = 22
    /// A hair of rounding to match the field corners — still unmistakably
    /// a square: the corner pixels stay painted.
    static let cornerRadius: CGFloat = 3
    static let checkedFill = Palette.navy
    static let uncheckedFill = Palette.surface
    static let uncheckedBorder = Palette.border
    static let tickColor = Palette.surface

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Self.cornerRadius)
                .fill(isOn ? Self.checkedFill : Self.uncheckedFill)
            RoundedRectangle(cornerRadius: Self.cornerRadius)
                .stroke(isOn ? Self.checkedFill : Self.uncheckedBorder, lineWidth: 1.5)
            if isOn {
                CheckmarkShape()
                    .stroke(
                        Self.tickColor,
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                    )
            }
        }
        .frame(width: Self.side, height: Self.side)
    }
}

/// `Keep me signed in` — a square checkbox and its label, toggling on tap.
///
/// Visual state only: nothing here persists anything. The session is held
/// in memory for the process lifetime and does not survive a relaunch
/// (docs/bootstrap.md §10 Q1, confirmed with Acme Bank).
struct KeepSignedInCheckbox: View {
    @Binding var isOn: Bool

    /// Drawn character for character (brief §4.1).
    static let labelText = "Keep me signed in"
    static let labelColor = Palette.textPrimary
    static let spacing: CGFloat = 10
    static let fontSize: CGFloat = 15

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            HStack(spacing: Self.spacing) {
                CheckboxBox(isOn: isOn)
                Text(Self.labelText)
                    .font(.system(size: Self.fontSize))
                    .foregroundColor(Self.labelColor)
            }
        }
        // `.plain` so the row keeps its palette colours rather than picking
        // up the system accent tint.
        .buttonStyle(.plain)
        .accessibilityIdentifier("login.keepMeSignedIn")
        .accessibilityLabel(Self.labelText)
        .accessibilityValue(isOn ? "checked" : "unchecked")
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 16) {
        KeepSignedInCheckbox(isOn: .constant(false))
        KeepSignedInCheckbox(isOn: .constant(true))
    }
    .padding(24)
    .background(Palette.background)
}
