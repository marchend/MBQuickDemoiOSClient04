import SwiftUI

/// One renderable element of the browser-chrome strip, left to right.
/// `BrowserChromeStripView.elements` is the single source of truth both
/// `body` renders from and `BrowserChromeStripViewTests` asserts against,
/// so the declared order can never drift from what's actually rendered.
enum ChromeStripElement: CaseIterable, Equatable {
    case padlock
    case urlLabel
    case oktaMark
    case oktaLabel
}

/// A static, inert strip styled to look like a browser address bar
/// framing a hosted Okta sign-in page — padlock, `acmebank.okta.com`, the
/// drawn Okta mark, the word "okta" — all on a white background.
///
/// Per docs/bootstrap.md "The one thing to get right before writing any
/// code": this is **pixels only**. It is a plain `HStack` of
/// `Text`/`Image`/`OktaMarkView`. There is no `Button`, no
/// `.onTapGesture`/`TapGesture`/`LongPressGesture`, no `NavigationLink`,
/// and no `WKWebView`/`SFSafariViewController`/`ASWebAuthenticationSession`
/// anywhere in this file or the types it composes. Tapping anywhere on
/// this view does nothing and shows no visual feedback — inertness is
/// structural (no interactive modifier exists to remove), not a disabled
/// style layered on top of something tappable.
struct BrowserChromeStripView: View {
    /// Render order, left to right. See `ChromeStripElement` doc comment.
    static let elements = ChromeStripElement.allCases

    /// Exposed as a named constant so unit tests can assert the exact
    /// palette token in use without any raw-literal drift.
    static let backgroundColor = Palette.surface

    private let oktaMarkSize: CGFloat = 16

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(Self.elements.enumerated()), id: \.offset) { _, element in
                self.element(for: element)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Self.backgroundColor)
    }

    @ViewBuilder
    private func element(for element: ChromeStripElement) -> some View {
        switch element {
        case .padlock:
            Image(systemName: "lock.fill")
                .font(.system(size: 12))
                .foregroundColor(Palette.textSecondary)
        case .urlLabel:
            Text("acmebank.okta.com")
                .font(.system(size: 13))
                .foregroundColor(Palette.textSecondary)
        case .oktaMark:
            OktaMarkView(size: oktaMarkSize)
        case .oktaLabel:
            Text("okta")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Palette.textPrimary)
        }
    }
}

#Preview {
    BrowserChromeStripView()
        .padding()
        .background(Palette.background)
}
