import SwiftUI

/// The bordered username input box on its own, without the `Username`
/// caption above it.
///
/// Split out from `UsernameField` so the rendering tests can sample its
/// pixels with nothing but the placeholder (or the typed value) in frame:
/// the caption's own antialiased glyphs blend through colours close enough
/// to `#8A8F98` to make a pixel count on the whole field meaningless.
struct UsernameInputBox: View {
    @Binding var username: String

    /// Drawn character for character (brief §4.1).
    static let placeholderText = "name@acmebank.com"

    /// **Explicitly** `#8A8F98` — never the platform's own placeholder
    /// colour. On iOS 26 that default renders *blue*, which reads as a
    /// filled-in value and makes the screen look broken (brief §4.1). That
    /// is why the placeholder below is our own `Text` overlay rather than
    /// `TextField`'s built-in prompt, which the OS styles for us.
    static let placeholderColor = Palette.placeholderGrey

    /// A typed value renders near-black, so an empty field and a filled one
    /// are obviously different at a glance (brief §8.6).
    static let valueColor = Palette.textPrimary

    static let height: CGFloat = 48
    static let horizontalInset: CGFloat = 14
    static let cornerRadius: CGFloat = 8
    static let fontSize: CGFloat = 16

    var body: some View {
        TextField("", text: $username)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(.emailAddress)
            .textContentType(.username)
            .submitLabel(.next)
            .font(.system(size: Self.fontSize))
            .foregroundColor(Self.valueColor)
            // Without this the caret and selection highlight are the system
            // accent (blue) — not a §4 palette token.
            .tint(Palette.navy)
            .accessibilityIdentifier("login.username")
            .accessibilityLabel(UsernameField.labelText)
            .padding(.horizontal, Self.horizontalInset)
            .frame(height: Self.height)
            .background(Palette.surface)
            .overlay(alignment: .leading) {
                if username.isEmpty {
                    Text(Self.placeholderText)
                        .font(.system(size: Self.fontSize))
                        .foregroundColor(Self.placeholderColor)
                        .padding(.horizontal, Self.horizontalInset)
                        // Decoration only: taps must reach the field under it.
                        .allowsHitTesting(false)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: Self.cornerRadius)
                    .stroke(Palette.border, lineWidth: 1)
            )
    }
}

/// The `Username` field: caption + input box, in that order (brief §4.1).
struct UsernameField: View {
    @Binding var username: String

    /// Drawn character for character (brief §4.1).
    static let labelText = "Username"
    static let captionSpacing: CGFloat = 6

    var body: some View {
        VStack(alignment: .leading, spacing: Self.captionSpacing) {
            FieldLabel(text: Self.labelText)
            UsernameInputBox(username: $username)
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        UsernameField(username: .constant(""))
        UsernameField(username: .constant("bankuser"))
    }
    .padding(24)
    .background(Palette.background)
}
