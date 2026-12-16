import SwiftUI

/// The `Sign in` button's appearance, written as a `ButtonStyle` so the
/// disabled state is **inert, not merely dimmed** (brief §4.1 / AC 3).
///
/// The default button style flashes its label on touch-down; that flash is
/// exactly the "it looks like it did something" signal a disabled button
/// must not give. Here the press treatment is gated on `isEnabled`, so
/// while the form is incomplete the rendered appearance is identical
/// whether `configuration.isPressed` is true or false — there is nothing
/// to see, and `.disabled` upstream means there is nothing to fire either.
struct SignInButtonStyle: ButtonStyle {
    let isEnabled: Bool

    static let enabledBackground = Palette.navy
    static let labelColor = Palette.surface
    /// Dimmed navy: the same §4 hue at reduced strength, so the palette
    /// rule (navy, white and greys only) still holds while the button
    /// plainly reads as unavailable.
    static let disabledBackgroundOpacity: Double = 0.3
    static let disabledLabelOpacity: Double = 0.75
    static let pressedOpacity: Double = 0.85
    static let height: CGFloat = 52
    static let cornerRadius: CGFloat = 10
    static let fontSize: CGFloat = 17

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: Self.fontSize, weight: .semibold))
            .foregroundColor(Self.labelColor.opacity(isEnabled ? 1 : Self.disabledLabelOpacity))
            .frame(maxWidth: .infinity)
            .frame(height: Self.height)
            .background(
                Self.enabledBackground
                    .opacity(isEnabled ? 1 : Self.disabledBackgroundOpacity)
            )
            .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius))
            .opacity(isEnabled && configuration.isPressed ? Self.pressedOpacity : 1)
    }
}

/// The full-width navy `Sign in` button.
struct SignInButton: View {
    let isEnabled: Bool
    let action: () -> Void

    /// Drawn character for character (brief §4.1).
    static let title = "Sign in"

    var body: some View {
        Button(action: action) {
            Text(Self.title)
        }
        .buttonStyle(SignInButtonStyle(isEnabled: isEnabled))
        .disabled(!isEnabled)
        .accessibilityIdentifier("login.signIn")
    }
}

#Preview {
    VStack(spacing: 16) {
        SignInButton(isEnabled: false, action: {})
        SignInButton(isEnabled: true, action: {})
    }
    .padding(24)
    .background(Palette.background)
}
