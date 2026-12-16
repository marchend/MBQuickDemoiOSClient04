import Foundation

/// Landing-screen display helpers for the generated `Customer` type
/// (`GET /api/home`'s `customer` object — see
/// `Generated/acme-mock-backend-login-v1/OpenAPIClient/Classes/OpenAPIs/Models/Customer.swift`).
/// An extension only, never a parallel struct — same contract-boundary
/// rule `HomeModels.swift`/`LoginModels.swift` already document.
extension Customer {
    /// `"Bankuser One"` — first + last name, space-joined (brief §4.2
    /// signed-in card).
    var fullName: String {
        "\(firstName) \(lastName)"
    }

    /// `"BO"` — first letter of first name + first letter of last name,
    /// both uppercased, for the circular avatar.
    var initials: String {
        let firstInitial = firstName.first.map { String($0) }?.uppercased() ?? ""
        let lastInitial = lastName.first.map { String($0) }?.uppercased() ?? ""
        return firstInitial + lastInitial
    }

    /// `"Authenticated via Okta · Customer cust-1002"` — the Okta pill's
    /// exact text (brief §4.2/§5.2).
    var oktaPillText: String {
        "Authenticated via \(authProvider) \u{00B7} Customer \(customerId)"
    }
}
