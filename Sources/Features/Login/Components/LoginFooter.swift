import SwiftUI

/// The `Secured by okta` bar pinned to the bottom of the Login screen
/// (brief §4.1 / AC 10).
///
/// Like everything else wearing that name in this app, it is a **drawn
/// decoration**: a vector mark our own code draws and a string we type.
/// There is no identity provider behind it, no SDK, no redirect
/// (docs/bootstrap.md, "The one thing to get right before writing any
/// code"). Nothing in this view is tappable.
struct LoginFooterView: View {
    /// Drawn character for character (brief §4.1).
    static let text = "Secured by okta"
    static let backgroundColor = Palette.surface
    static let textColor = Palette.textSecondary
    static let separatorColor = Palette.border
    static let markSize: CGFloat = 14
    static let fontSize: CGFloat = 13
    static let verticalPadding: CGFloat = 14

    var body: some View {
        HStack(spacing: 6) {
            OktaMarkView(size: Self.markSize)
            Text(Self.text)
                .font(.system(size: Self.fontSize))
                .foregroundColor(Self.textColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Self.verticalPadding)
        .background(Self.backgroundColor)
        .overlay(alignment: .top) {
            Self.separatorColor
                .frame(height: 1)
        }
    }
}

#Preview {
    VStack {
        Spacer()
        LoginFooterView()
    }
    .background(Palette.background)
}
