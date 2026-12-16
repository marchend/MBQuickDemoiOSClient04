import SwiftUI

/// One vertical section of the Login screen, top to bottom, in the §4.1
/// order. `LoginView.sectionOrder` is the single source of truth that
/// `body` renders from and `LoginViewTests` asserts against, so the
/// declared order can never drift from what is actually on screen — the
/// same arrangement `BrowserChromeStripView` uses for its elements.
///
/// The `Secured by okta` footer is deliberately *not* a case here: it is
/// pinned to the bottom edge with `.safeAreaInset`, outside the scrolling
/// column, so it stays put whatever the content above it does (AC 10).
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

    static let logoSize: CGFloat = 72
    static let horizontalInset: CGFloat = 24

    var body: some View {
        ZStack {
            Palette.background
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(Self.sectionOrder.enumerated()), id: \.offset) { _, section in
                        self.section(for: section)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        // The footer lives in the safe-area inset rather than at the end of
        // the scrolling column, so it is pinned to the bottom edge whether
        // the keyboard is up or dismissed (AC 10).
        .safeAreaInset(edge: .bottom, spacing: 0) {
            LoginFooterView()
        }
    }

    @ViewBuilder
    private func section(for section: LoginSection) -> some View {
        switch section {
        case .chromeStrip:
            // The strip sizes itself to its contents; the full-width white
            // bar and hairline behind it are what make it read as an
            // address bar across the top of the screen.
            BrowserChromeStripView()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.surface)
                .overlay(alignment: .bottom) {
                    Palette.border
                        .frame(height: 1)
                }
                .padding(.bottom, 36)

        case .logo:
            AcmeHexagonView(size: Self.logoSize)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.bottom, 16)

        case .title:
            Text(Self.titleText)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Palette.navy)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, Self.horizontalInset)
                .padding(.bottom, 4)

        case .subtitle:
            Text(Self.subtitleText)
                .font(.system(size: 16))
                .foregroundColor(Palette.textSecondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, Self.horizontalInset)
                .padding(.bottom, 28)

        case .usernameField:
            UsernameField(username: $viewModel.username)
                .padding(.horizontal, Self.horizontalInset)
                .padding(.bottom, 16)

        case .passwordField:
            PasswordField(
                password: $viewModel.password,
                isPasswordVisible: $viewModel.isPasswordVisible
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
            .padding(.top, 8)
            .padding(.horizontal, Self.horizontalInset)

        case .keepSignedIn:
            KeepSignedInCheckbox(isOn: $viewModel.isKeepSignedIn)
                .padding(.top, 20)
                .padding(.horizontal, Self.horizontalInset)

        case .signInButton:
            SignInButton(isEnabled: viewModel.isSignInEnabled) {
                viewModel.signInTapped()
            }
            .padding(.top, 24)
            .padding(.horizontal, Self.horizontalInset)
            .padding(.bottom, 32)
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
