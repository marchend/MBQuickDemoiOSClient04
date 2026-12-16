import SwiftUI

/// The almond outline of the eye icon: two quadratic curves meeting at the
/// left and right points. Pure vector geometry — deliberately **not**
/// `Image(systemName: "eye")`, for the same reason `PadlockView` avoids
/// `lock.fill`: an SF Symbol's metrics and weight shift with the OS
/// version, and nothing on this screen may be inherited from a platform
/// default (brief §4.1).
struct EyeOutlineShape: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let halfWidth = side * 0.44
        // The quadratic's apex sits at half the control offset, so the eye
        // opens to ±(side * 0.30) above and below the center line.
        let controlOffset = side * 0.60

        var path = Path()
        path.move(to: CGPoint(x: center.x - halfWidth, y: center.y))
        path.addQuadCurve(
            to: CGPoint(x: center.x + halfWidth, y: center.y),
            control: CGPoint(x: center.x, y: center.y - controlOffset)
        )
        path.addQuadCurve(
            to: CGPoint(x: center.x - halfWidth, y: center.y),
            control: CGPoint(x: center.x, y: center.y + controlOffset)
        )
        path.closeSubpath()
        return path
    }
}

/// The pupil: a single filled circle at the center of the eye.
struct EyePupilShape: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = side * 0.14

        var path = Path()
        path.addEllipse(in: CGRect(
            x: center.x - radius,
            y: center.y - radius,
            width: radius * 2,
            height: radius * 2
        ))
        return path
    }
}

/// The diagonal stroked across the eye while the password is revealed —
/// the "tap to hide it again" state.
struct EyeSlashShape: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let center = CGPoint(x: rect.midX, y: rect.midY)

        var path = Path()
        path.move(to: CGPoint(x: center.x - side * 0.40, y: center.y + side * 0.34))
        path.addLine(to: CGPoint(x: center.x + side * 0.40, y: center.y - side * 0.34))
        return path
    }
}

/// The eye icon beside the password field, drawn from vector primitives.
/// `isSlashed` is true while the password is **revealed**, so the icon
/// always shows what the next tap will do.
struct EyeIconView: View {
    let size: CGFloat
    let isSlashed: Bool

    /// Exposed as a named constant so the unit tests can pin the exact
    /// palette token without any raw-literal drift.
    static let strokeColor = Palette.textSecondary

    var body: some View {
        ZStack {
            EyeOutlineShape()
                .stroke(Self.strokeColor, style: StrokeStyle(lineWidth: size * 0.08, lineJoin: .round))
            EyePupilShape()
                .fill(Self.strokeColor)
            if isSlashed {
                EyeSlashShape()
                    .stroke(Self.strokeColor, style: StrokeStyle(lineWidth: size * 0.08, lineCap: .round))
            }
        }
        .frame(width: size, height: size)
    }
}

/// The bordered password input box: a masked `SecureField` by default, a
/// plain `TextField` while revealed, plus the eye button that flips
/// between them (brief §4.1 / AC 2).
///
/// Both branches read and write the *same* `password` binding, so toggling
/// never loses what the customer typed.
///
/// The reveal state arrives as a plain value plus a tap to report, rather
/// than a `Binding` this view flips itself: the eye button therefore runs
/// `LoginViewModel.togglePasswordVisibility()`, so the method the unit
/// tests drive is the method a real tap reaches.
struct PasswordInputBox: View {
    @Binding var password: String
    let isPasswordVisible: Bool
    let onToggleVisibility: () -> Void

    static let valueColor = Palette.textPrimary
    static let height: CGFloat = 48
    static let horizontalInset: CGFloat = 14
    static let cornerRadius: CGFloat = 8
    static let fontSize: CGFloat = 16
    static let eyeSize: CGFloat = 22

    /// VoiceOver copy for the eye button. Not drawn on screen — the button
    /// is the icon — so it is not one of the §4.1 literal strings.
    static let revealAccessibilityLabel = "Show password"
    static let hideAccessibilityLabel = "Hide password"

    var body: some View {
        HStack(spacing: 10) {
            Group {
                if isPasswordVisible {
                    TextField("", text: $password)
                } else {
                    SecureField("", text: $password)
                }
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .textContentType(.password)
            .submitLabel(.go)
            .font(.system(size: Self.fontSize))
            .foregroundColor(Self.valueColor)
            // Without this the caret is the system accent (blue).
            .tint(Palette.navy)
            .accessibilityIdentifier("login.password")
            .accessibilityLabel(PasswordField.labelText)

            Button {
                onToggleVisibility()
            } label: {
                EyeIconView(size: Self.eyeSize, isSlashed: isPasswordVisible)
            }
            // `.plain` so the icon keeps its own palette colour instead of
            // picking up the system accent tint.
            .buttonStyle(.plain)
            .accessibilityIdentifier("login.passwordVisibilityToggle")
            .accessibilityLabel(
                isPasswordVisible ? Self.hideAccessibilityLabel : Self.revealAccessibilityLabel
            )
        }
        .padding(.horizontal, Self.horizontalInset)
        .frame(height: Self.height)
        .background(Palette.surface)
        .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: Self.cornerRadius)
                .stroke(Palette.border, lineWidth: 1)
        )
    }
}

/// The `Password` field: caption + input box, in that order (brief §4.1).
struct PasswordField: View {
    @Binding var password: String
    let isPasswordVisible: Bool
    let onToggleVisibility: () -> Void

    /// Drawn character for character (brief §4.1).
    static let labelText = "Password"
    static let captionSpacing: CGFloat = 6

    var body: some View {
        VStack(alignment: .leading, spacing: Self.captionSpacing) {
            FieldLabel(text: Self.labelText)
            PasswordInputBox(
                password: $password,
                isPasswordVisible: isPasswordVisible,
                onToggleVisibility: onToggleVisibility
            )
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        PasswordField(
            password: .constant("sw0rdfish"),
            isPasswordVisible: false,
            onToggleVisibility: {}
        )
        PasswordField(
            password: .constant("sw0rdfish"),
            isPasswordVisible: true,
            onToggleVisibility: {}
        )
    }
    .padding(24)
    .background(Palette.background)
}
