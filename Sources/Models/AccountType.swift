import Foundation

/// `Account.ModelType` — the generated enum backing `GET /api/home`'s
/// `accounts[].type` (`CHEQUING`/`SAVINGS`/`CREDIT`/`INVESTMENT` — see
/// `Generated/acme-mock-backend-login-v1/OpenAPIClient/Classes/OpenAPIs/Models/Account.swift`)
/// — already has exactly the four raw values this screen needs.
/// `AccountType` is a type alias to it, never a parallel enum: per the
/// contract-boundary rule already established in `HomeModels.swift`, a
/// second account-type enum here would drift from the generated contract
/// with nothing to catch it (and, in this single compiled module, would
/// not even be possible — `Account` already owns a nested `ModelType`).
typealias AccountType = Account.ModelType

extension Account.ModelType {
    /// Landing-screen account-row label (brief §4.2/§5.2): `Chequing`,
    /// `Savings`, `Credit Card`, `Investment`.
    var displayName: String {
        switch self {
        case .chequing:
            return "Chequing"
        case .savings:
            return "Savings"
        case .credit:
            return "Credit Card"
        case .investment:
            return "Investment"
        }
    }
}
