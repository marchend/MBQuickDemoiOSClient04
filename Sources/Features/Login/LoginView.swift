import SwiftUI

/// One vertical section of the Login screen, top to bottom, in the §4.1
/// order. `LoginView.sectionOrder` is the single source of truth that
/// `body` renders from and `LoginViewTests` asserts against, so the
/// declared order can never drift from what is actually on screen — the
/// same arrangement `BrowserChromeStripView` uses for its elements.
///
/// The `Secured by okta` footer is deliberately *not* a case here: it is
/// pinned to the bottom edge with `.safeAreaInset`, outside the column, so
/// it stays put whatever the content above it does (AC 10).
enum LoginSection: CaseIterable, Equatable {
    case chromeStrip
    case logo
    case title
    case subtitle
    case usernameField
    case passwordField
    case hint
    case keepSignedIn
    case signInButton
}

/// The Login screen (brief §4.1) — the first screen the app presents.
///
/// Static layout and local field state only. No networking, no navigation,
/// no persistence: posting the credentials to `POST /api/login`, the
/// spinner, the wrong-credentials / unreachable-server messages and the
/// move to the Landing screen are MBQDM04-9's work.
///
/// The Okta-looking chrome at the top is drawn decoration — a vector strip
/// and string literals this app paints itself. There is no web view, no
/// redirect and no hosted sign-in page anywhere in this file.
struct LoginView: View {
    @StateObject private var viewModel: LoginViewModel

    /// Renders a specific field state (e.g. one field filled, hint
    /// showing), so tests and previews don't have to drive the keyboard.
    ///
    /// `@MainActor` because `LoginViewModel` is — the screen is only ever
    /// built from the main actor (the app's `WindowGroup`, a preview, a
    /// `@MainActor` test).
    @MainActor
    init(viewModel: LoginViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    /// Default-constructs its own view model — the app's own entry point.
    ///
    /// Spelled as a second initializer rather than a
    /// `viewModel: LoginViewModel = LoginViewModel()` default argument:
    /// a default-argument expression is evaluated in a *nonisolated*
    /// context whatever isolation the initializer itself carries, so
    /// constructing the `@MainActor` view model there does not compile.
    /// In an initializer *body* the main-actor isolation does apply.
    @MainActor
    init() {
        _viewModel = StateObject(wrappedValue: LoginViewModel())
    }

    /// Render order, top to bottom. See `LoginSection`.
    static let sectionOrder = LoginSection.allCases

    /// Drawn character for character (brief §4.1).
    static let titleText = "Acme Bank"
    /// Drawn character for character (brief §4.1).
    static let subtitleText = "Sign in to your account"

    static let horizontalInset: CGFloat = 24

    /// The column's vertical rhythm, in two sets.
    ///
    /// The whole form is only ~570pt tall, so it fits an 844pt iPhone with
    /// room to spare — but the screenshot evidence for this screen came
    /// back from a ~610pt window, and at that height the fixed spacing
    /// pushed the password box, the hint, the checkbox and `Sign in` below
    /// the pinned footer: the screen appeared to end at the word
    /// "Password". "`Sign in` is inert **and it must look inert**" (§4.1)
    /// can only be read by someone who can see the button, so the column
    /// compresses to fit rather than relying on the customer discovering
    /// that it scrolls.
    struct Metrics {
        let logoSize: CGFloat
        let afterChromeStrip: CGFloat
        let afterLogo: CGFloat
        let afterTitle: CGFloat
        let afterSubtitle: CGFloat
        let betweenFields: CGFloat
        let beforeHint: CGFloat
        let beforeKeepSignedIn: CGFloat
        let beforeSignInButton: CGFloat
        let belowSignInButton: CGFloat

        /// What a full-height iPhone shows.
        static let comfortable = Metrics(
            logoSize: 72,
            afterChromeStrip: 36,
            afterLogo: 16,
            afterTitle: 4,
            afterSubtitle: 28,
            betweenFields: 16,
            beforeHint: 8,
            beforeKeepSignedIn: 20,
            beforeSignInButton: 24,
            belowSignInButton: 32
        )

        /// The same sections in the same order, tighter gaps — chosen
        /// automatically when `comfortable` would not fit the window.
        static let compact = Metrics(
            logoSize: 48,
            afterChromeStrip: 16,
            afterLogo: 8,
            afterTitle: 2,
            afterSubtitle: 14,
            betweenFields: 10,
            beforeHint: 6,
            beforeKeepSignedIn: 12,
            beforeSignInButton: 14,
            belowSignInButton: 12
        )
    }

    var body: some View {
        ZStack {
            Palette.background
                .ignoresSafeArea()

            // Every section is on screen at once: roomy spacing when the
            // window has the height for it, compact spacing when it does
            // not, and a `ScrollView` only as the last resort (very large
            // Dynamic Type, or the keyboard halving the window).
            ViewThatFits(in: .vertical) {
                column(metrics: .comfortable)
                column(metrics: .compact)
                ScrollView {
                    column(metrics: .compact)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .frame(maxHeight: .infinity, alignment: .top)
        }
        // The footer lives in the safe-area inset rather than at the end of
        // the column, so it is pinned to the bottom edge whether the
        // keyboard is up or dismissed (AC 10).
        .safeAreaInset(edge: .bottom, spacing: 0) {
            LoginFooterView()
        }
    }

    /// The §4.1 column, top to bottom, at a given vertical rhythm. Every
    /// candidate `ViewThatFits` weighs renders the same `sectionOrder`, so
    /// compressing to fit can never drop or reorder a section.
    private func column(metrics: Metrics) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(Self.sectionOrder.enumerated()), id: \.offset) { _, section in
                self.section(for: section, metrics: metrics)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func section(for section: LoginSection, metrics: Metrics) -> some View {
        switch section {
        case .chromeStrip:
            // The strip sizes itself to its contents; the full-width white
            // bar and hairline behind it are what make it read as an
            // address bar across the top of the screen.
            BrowserChromeStripView()
                .frame(maxWidth: .infinity, alignment: .leading)
                // The white bar runs all the way to the top edge, behind
                // the status bar, the way a browser's address bar does.
                // Without `ignoresSafeAreaEdges` the page background shows
                // above it (~62pt on a notched device) — which is exactly
                // what the device evidence on this screen caught, while
                // the unit test was sampling a zeroed safe area and seeing
                // white. `test_chromeStripBar_reachesTheTopEdge_underAStatusBarInset`
                // now pins this under a real inset.
                .background(Palette.surface, ignoresSafeAreaEdges: .top)
                .overlay(alignment: .bottom) {
                    Palette.border
                        .frame(height: 1)
                }
                .padding(.bottom, metrics.afterChromeStrip)

        case .logo:
            AcmeHexagonView(size: metrics.logoSize)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.bottom, metrics.afterLogo)

        case .title:
            Text(Self.titleText)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Palette.navy)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, Self.horizontalInset)
                .padding(.bottom, metrics.afterTitle)

        case .subtitle:
            Text(Self.subtitleText)
                .font(.system(size: 16))
                .foregroundColor(Palette.textSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, Self.horizontalInset)
                .padding(.bottom, metrics.afterSubtitle)

        case .usernameField:
            UsernameField(username: $viewModel.username)
                .padding(.horizontal, Self.horizontalInset)
                .padding(.bottom, metrics.betweenFields)

        case .passwordField:
            PasswordField(
                password: $viewModel.password,
                isPasswordVisible: viewModel.isPasswordVisible,
                onToggleVisibility: { viewModel.togglePasswordVisibility() }
            )
            .padding(.horizontal, Self.horizontalInset)

        case .hint:
            // Directly under the password field, and only while exactly one
            // field is filled — a disabled button has to say why (AC 4/5).
            Group {
                if viewModel.shouldShowHint {
                    Text(LoginViewModel.hintText)
                        .font(.system(size: 13))
                        .foregroundColor(Palette.textSecondary)
                        .accessibilityIdentifier("login.hint")
                }
            }
            .padding(.top, metrics.beforeHint)
            .padding(.horizontal, Self.horizontalInset)

        case .keepSignedIn:
            // The tap goes through the view model rather than mutating a
            // binding in place, so `LoginViewModel.toggleKeepSignedIn()`
            // is the one path both the checkbox and its tests exercise.
            KeepSignedInCheckbox(isOn: viewModel.isKeepSignedIn) {
                viewModel.toggleKeepSignedIn()
            }
            .padding(.top, metrics.beforeKeepSignedIn)
            .padding(.horizontal, Self.horizontalInset)

        case .signInButton:
            SignInButton(isEnabled: viewModel.isSignInEnabled) {
                viewModel.signInTapped()
            }
            .padding(.top, metrics.beforeSignInButton)
            .padding(.horizontal, Self.horizontalInset)
            .padding(.bottom, metrics.belowSignInButton)
        }
    }
}

/// Builds a view model in a given field state, for the previews below.
@MainActor
private func previewViewModel(username: String = "", password: String = "") -> LoginViewModel {
    let model = LoginViewModel()
    model.username = username
    model.password = password
    return model
}

#Preview("Empty — Sign in inert") {
    LoginView()
}

#Preview("Username only — hint showing") {
    LoginView(viewModel: previewViewModel(username: "bankuser"))
}

#Preview("Both filled — Sign in live") {
    LoginView(viewModel: previewViewModel(username: "bankuser", password: "demo1234"))
}
