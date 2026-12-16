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

/// The padlock body: a rounded rectangle occupying the lower portion of
/// the mark. Pure vector geometry — no bitmap, no SF Symbol — so its
/// metrics are ours and do not shift with the OS version (docs/bootstrap.md:
/// "No acceptance criterion in this project is satisfied by 'use the
/// platform default.'").
struct PadlockBodyShape: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let originY = rect.midY - side / 2
        let bodyWidth = side * 0.72
        let bodyHeight = side * 0.5

        return Path(
            roundedRect: CGRect(
                x: rect.midX - bodyWidth / 2,
                y: originY + side * 0.42,
                width: bodyWidth,
                height: bodyHeight
            ),
            cornerRadius: side * 0.12
        )
    }
}

/// The padlock shackle: an open semicircular arc sitting on top of the
/// body, meant to be `stroke`d rather than filled (the same two-shapes-in-a-
/// `ZStack` composition `OktaMarkView` uses). Pure vector geometry.
struct PadlockShackleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let originY = rect.midY - side / 2
        // The arc's center sits on the body's top edge, so the half-ring
        // rises above it and its ends meet the body.
        let center = CGPoint(x: rect.midX, y: originY + side * 0.42)

        var path = Path()
        path.addArc(
            center: center,
            radius: side * 0.24,
            startAngle: .degrees(180),
            endAngle: .degrees(360),
            clockwise: false
        )
        return path
    }
}

/// The address-bar padlock, drawn entirely from vector primitives.
///
/// Deliberately **not** `Image(systemName: "lock.fill")`: brief §4 says the
/// components are "drawn in code as vector shapes… we are not supplying
/// image assets and do not want any", and an SF Symbol's metrics and weight
/// vary by OS version. `size`-parameterized like the other marks.
struct PadlockView: View {
    let size: CGFloat

    /// Exposed as a named constant so unit tests can assert the exact
    /// palette token in use without any raw-literal drift.
    static let strokeColor = Palette.textSecondary

    var body: some View {
        ZStack {
            PadlockShackleShape()
                .stroke(
                    Self.strokeColor,
                    style: StrokeStyle(lineWidth: size * 0.12, lineCap: .round)
                )
            PadlockBodyShape()
                .fill(Self.strokeColor)
        }
        .frame(width: size, height: size)
    }
}

/// A static, inert strip styled to look like a browser address bar
/// framing a hosted Okta sign-in page — padlock, `acmebank.okta.com`, the
/// drawn Okta mark, the word "okta" — all on a white background.
///
/// Per docs/bootstrap.md "The one thing to get right before writing any
/// code": this is **pixels only**. It is a plain `HStack` of
/// `Text`/`PadlockView`/`OktaMarkView`. There is no `Button`, no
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

    /// The address-bar text, drawn character for character (brief §4).
    /// `body` renders this constant directly, so the string pinned by
    /// `BrowserChromeStripViewTests.test_urlText_isDrawnCharacterForCharacter`
    /// is the string that ships — a typo here fails that test.
    static let urlText = "acmebank.okta.com"

    /// The lowercase wordmark beside the drawn Okta mark, character for
    /// character. Rendered from this constant, same as `urlText`.
    static let oktaWordmarkText = "okta"

    private let oktaMarkSize: CGFloat = 16
    private let padlockSize: CGFloat = 14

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
            PadlockView(size: padlockSize)
        case .urlLabel:
            Text(Self.urlText)
                .font(.system(size: 13))
                .foregroundColor(Palette.textSecondary)
        case .oktaMark:
            OktaMarkView(size: oktaMarkSize)
        case .oktaLabel:
            Text(Self.oktaWordmarkText)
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
