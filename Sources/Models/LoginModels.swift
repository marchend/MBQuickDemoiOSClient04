import Foundation

/// The login payload types — `LoginRequest`, `LoginResponse` — are the
/// AUTHORITATIVE generated types from the `acme-mock-backend-login-v1`
/// contract, under
/// `Generated/acme-mock-backend-login-v1/OpenAPIClient/Classes/OpenAPIs/Models/`
/// (contract: `POST /api/login` — see
/// `contracts/acme-mock-backend-login-v1.openapi.yaml`). They are compiled
/// directly into this target via `project.yml`'s `sources:` list.
///
/// This file intentionally defines no parallel/hand-rolled Codable type for
/// the login request/response — per the contract-boundary rule, a second
/// `LoginRequest`/`LoginResponse` here would drift from the generated
/// contract (field names, required-ness) with nothing to catch it. It
/// exists as the documented home for login-model concerns; today there are
/// none beyond "use the generated types directly."
