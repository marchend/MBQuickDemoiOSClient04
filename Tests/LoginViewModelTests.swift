import XCTest
@testable import MBQuickDemoiOSClient

/// The Login screen's field-state truth table (brief §4.1, AC 3-6) and the
/// two toggles it owns.
///
/// The button-enablement and hint rules are the exact pair the last dry run
/// broke on — a dimmed button with no explanation — so all four
/// combinations are enumerated here rather than spot-checked.
@MainActor
final class LoginViewModelTests: XCTestCase {

    // MARK: - Truth table: both fields empty

    func test_bothFieldsEmpty_signInDisabled_andNoHint() {
        let model = LoginViewModel()

        XCTAssertFalse(model.isSignInEnabled, "Sign in must be inert with both fields empty")
        XCTAssertFalse(
            model.shouldShowHint,
            "the resting state needs no explanation — the hint is for a half-filled form"
        )
    }

    // MARK: - Truth table: only the username filled

    func test_onlyUsernameFilled_signInDisabled_andHintShown() {
        let model = LoginViewModel()
        model.username = "bankuser"

        XCTAssertFalse(model.isSignInEnabled)
        XCTAssertTrue(model.shouldShowHint, "AC 5: the hint must explain why Sign in is disabled")
    }

    // MARK: - Truth table: only the password filled

    func test_onlyPasswordFilled_signInDisabled_andHintShown() {
        let model = LoginViewModel()
        model.password = "demo1234"

        XCTAssertFalse(model.isSignInEnabled)
        XCTAssertTrue(model.shouldShowHint, "AC 4: the hint must explain why Sign in is disabled")
    }

    // MARK: - Truth table: both fields filled

    func test_bothFieldsFilled_signInEnabled_andNoHint() {
        let model = LoginViewModel()
        model.username = "bankuser"
        model.password = "demo1234"

        XCTAssertTrue(model.isSignInEnabled, "AC 6: Sign in goes live once both fields have content")
        XCTAssertFalse(model.shouldShowHint, "nothing left to explain once the button is live")
    }

    /// A single character is enough — this slice gates on emptiness, not on
    /// any format rule the brief never specified.
    func test_oneCharacterInEachField_isEnoughToEnableSignIn() {
        let model = LoginViewModel()
        model.username = "a"
        model.password = "b"

        XCTAssertTrue(model.isSignInEnabled)
        XCTAssertFalse(model.shouldShowHint)
    }

    /// Clearing a field puts the screen straight back to disabled + hint,
    /// which is what a customer deleting their typing sees.
    func test_clearingTheUsername_disablesSignIn_andBringsTheHintBack() {
        let model = LoginViewModel()
        model.username = "bankuser"
        model.password = "demo1234"
        XCTAssertTrue(model.isSignInEnabled)

        model.username = ""

        XCTAssertFalse(model.isSignInEnabled)
        XCTAssertTrue(model.shouldShowHint)
    }

    // MARK: - The hint string, character for character

    func test_hintText_isDrawnCharacterForCharacter() {
        XCTAssertEqual(LoginViewModel.hintText, "Enter your username and password to continue.")
    }

    // MARK: - Password mask / reveal

    func test_passwordIsMaskedByDefault() {
        XCTAssertFalse(LoginViewModel().isPasswordVisible, "AC 2: masked by default")
    }

    func test_togglePasswordVisibility_flipsAndFlipsBack_preservingTheTypedValue() {
        let model = LoginViewModel()
        model.password = "demo1234"

        model.togglePasswordVisibility()
        XCTAssertTrue(model.isPasswordVisible)
        XCTAssertEqual(model.password, "demo1234", "revealing must not disturb the typed value")

        model.togglePasswordVisibility()
        XCTAssertFalse(model.isPasswordVisible, "AC 2: tapping again re-masks")
        XCTAssertEqual(model.password, "demo1234", "re-masking must not disturb it either")
    }

    // MARK: - Keep me signed in

    func test_keepSignedIn_startsOff_andTogglesOnEachTap() {
        let model = LoginViewModel()
        XCTAssertFalse(model.isKeepSignedIn)

        model.toggleKeepSignedIn()
        XCTAssertTrue(model.isKeepSignedIn)

        model.toggleKeepSignedIn()
        XCTAssertFalse(model.isKeepSignedIn)
    }

    // MARK: - Sign in is inert in this slice

    /// AC 3: tapping produces **no action**. The button is `.disabled`
    /// while the form is incomplete, and `signInTapped()` guards on the
    /// same condition, so neither path can mutate the screen. This pins
    /// that: calling it in every field state leaves the state untouched.
    ///
    /// When MBQDM04-9 adds the `POST /api/login` call it will have to
    /// change this test deliberately — which is the point.
    func test_signInTapped_changesNothing_inEveryFieldState() {
        let states: [(username: String, password: String)] = [
            ("", ""),
            ("bankuser", ""),
            ("", "demo1234"),
            ("bankuser", "demo1234")
        ]

        for state in states {
            let model = LoginViewModel()
            model.username = state.username
            model.password = state.password

            model.signInTapped()

            XCTAssertEqual(model.username, state.username)
            XCTAssertEqual(model.password, state.password)
            XCTAssertFalse(model.isPasswordVisible)
            XCTAssertFalse(model.isKeepSignedIn)
        }
    }
}
