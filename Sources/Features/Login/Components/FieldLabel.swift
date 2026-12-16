import SwiftUI

/// The small caption above a Login form field (`Username`, `Password`).
///
/// One implementation for both fields so their type size, weight and colour
/// can never drift apart — and so every value is set explicitly from a
/// `Palette` token rather than inherited from a platform default (brief
/// §4.1: "No acceptance criterion in this brief is satisfied by 'use the
/// platform default.'").
struct FieldLabel: View {
    let text: String

    static let textColor = Palette.textSecondary
    static let fontSize: CGFloat = 13

    var body: some View {
        Text(text)
            .font(.system(size: Self.fontSize, weight: .semibold))
            .foregroundColor(Self.textColor)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: 8) {
        FieldLabel(text: "Username")
        FieldLabel(text: "Password")
    }
    .padding()
    .background(Palette.background)
}
