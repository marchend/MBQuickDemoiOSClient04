import Combine
import Foundation

/// Holds the authenticated session **in memory only**, for the process
/// lifetime — no Keychain, no disk, nothing that survives a relaunch.
/// "Keep me signed in" is a visual toggle only (docs/bootstrap.md §10 Q1);
/// this type never references a persistence API. `@MainActor` because it's
/// an `ObservableObject` views bind to directly.
@MainActor
final class SessionStore: ObservableObject {
    @Published private(set) var token: String?
    @Published private(set) var customerId: String?
    @Published private(set) var firstName: String?

    var isAuthenticated: Bool { token != nil }

    init() {}

    /// Records a successful `BankService.login` result.
    func start(token: String, customerId: String, firstName: String) {
        self.token = token
        self.customerId = customerId
        self.firstName = firstName
    }

    /// Discards the token client-side. There is no logout endpoint
    /// (docs/bootstrap.md §10 Q2) — signing out is purely a local state
    /// reset back to the fields the Login screen started with.
    func signOut() {
        token = nil
        customerId = nil
        firstName = nil
    }
}
