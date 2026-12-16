import Combine
import Foundation

/// Local view state for the Login screen (brief §4.1).
///
/// Deliberately holds **nothing but UI state**: no `URLSession`, no
/// `BankService`, no `SessionStore`, no persistence of any kind. Posting the
/// typed credentials to `POST /api/login`, the spinner, the error messages
/// and the move to the Landing screen are the follow-on story's work
/// (MBQDM04-9, "[iOS] Wire Login to POST /api/login"); this slice is the
/// static layout and the field states only.
///
/// `@MainActor` because it is an `ObservableObject` the view binds to
/// directly — the same shape as `SessionStore`.
@MainActor
final class LoginViewModel: ObservableObject {
    @Published var username: String = ""
    @Published var password: String = ""

    /// Drives the password field's mask/reveal toggle. The typed value
    /// lives in `password` regardless, so flipping this never loses it.
    @Published var isPasswordVisible: Bool = false

    /// "Keep me signed in" is a **visual** toggle only for this slice
    /// (docs/bootstrap.md §10 Q1, confirmed with Acme Bank): nothing here
    /// writes to disk or the Keychain, and the session does not survive a
    /// relaunch.
    @Published var isKeepSignedIn: Bool = false

    /// The hint shown under the password field, drawn character for
    /// character from this constant (brief §4.1).
    static let hintText = "Enter your username and password to continue."

    /// `Sign in` is live only once both fields have something in them
    /// (brief §4.1). Emptiness, not validity: this slice does no format
    /// checking, and the service decides whether the credentials are good.
    var isSignInEnabled: Bool {
        !username.isEmpty && !password.isEmpty
    }

    /// A disabled button must say *why* it is disabled (brief §4.1) — but
    /// only once the customer has started filling the form. Both fields
    /// empty is the screen's resting state and explains itself; both
    /// filled needs no explanation either, because the button is live.
    /// So: exactly one of the two filled.
    var shouldShowHint: Bool {
        username.isEmpty != password.isEmpty
    }

    /// The eye button's action. `PasswordInputBox` reports its tap here
    /// (`onToggleVisibility`) rather than flipping a `Binding` in place,
    /// so this method is on the path a real tap takes — which is what
    /// makes `test_togglePasswordVisibility_flipsAndFlipsBack_preservingTheTypedValue`
    /// cover the control rather than a parallel path nothing calls.
    func togglePasswordVisibility() {
        isPasswordVisible.toggle()
    }

    /// The checkbox's action. `KeepSignedInCheckbox` reports its tap here
    /// (`onToggle`) for the same reason: one path, exercised by both the
    /// screen and `test_keepSignedIn_startsOff_andTogglesOnEachTap`.
    func toggleKeepSignedIn() {
        isKeepSignedIn.toggle()
    }

    /// Tapping `Sign in`.
    ///
    /// Inert in two independent ways while the form is incomplete: the view
    /// marks the button `.disabled` *and* this guard rejects the call, so a
    /// tap can never fire an action (brief §4.1 / AC 3 — "a button that can
    /// be tapped and does nothing is worse than a dimmed one").
    ///
    /// There is nothing to run on the enabled path **in this story**: the
    /// network call is explicitly out of scope here and lands in MBQDM04-9,
    /// which replaces this body with the `POST /api/login` call. Nothing in
    /// this slice claims a customer can sign in yet.
    func signInTapped() {
        guard isSignInEnabled else { return }
    }
}
