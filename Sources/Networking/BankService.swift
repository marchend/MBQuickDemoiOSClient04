import Foundation

/// The MVVM networking seam every screen depends on — exactly the two
/// operations the brief pins: authenticate, then fetch everything the
/// Landing screen shows in one call (see
/// `contracts/acme-mock-backend-login-v1.openapi.yaml`). Both are
/// `async throws` so a `@MainActor` view model can `await` them directly.
/// A protocol so `URLSessionBankService` can be substituted with a fake or
/// a `URLProtocol`-stubbed instance in tests (see `Tests/BankServiceTests.swift`).
protocol BankService {
    /// `POST /api/login` — contract `acme-mock-backend-login-v1`.
    func login(username: String, password: String) async throws -> LoginResponse

    /// `GET /api/home` — contract `acme-mock-backend-home-v1`. `token` is
    /// the bearer token returned by `login`.
    func fetchHomeData(token: String) async throws -> HomeResponse
}

/// Errors a `BankService` conformer throws. Kept separate from the
/// generated `ModelErrorResponse` (the wire shape of a non-2xx body) so
/// callers can switch on it without depending on decoding internals.
enum BankServiceError: Error, Equatable {
    /// The response wasn't an `HTTPURLResponse` at all.
    case invalidResponse
    /// A non-2xx HTTP status, with the server's `error` message when the
    /// body decoded as `ModelErrorResponse`.
    case server(statusCode: Int, message: String?)
}
