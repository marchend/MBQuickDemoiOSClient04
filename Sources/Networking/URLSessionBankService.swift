import Foundation

/// `URLSession`-backed `BankService` conformance. Injects `URLSession` so
/// tests can substitute a `URLProtocol` stub (see
/// `Tests/BankServiceTests.swift`) without touching the network, and reads
/// `API_BASE_URL` from the host app's `Info.plist` at runtime — never a
/// literal host in source (see `Config/Secrets.example.xcconfig` / README
/// "Configuring the base URL").
final class URLSessionBankService: BankService {
    private let session: URLSession
    let baseURL: URL

    /// - Parameters:
    ///   - session: Defaults to `.shared`; pass a session configured with a
    ///     stub `URLProtocol` in tests.
    ///   - baseURL: Defaults to `API_BASE_URL` from `Bundle.main`'s
    ///     Info.plist. Overridable so tests never depend on the build's
    ///     configured host.
    init(session: URLSession = .shared, baseURL: URL = URLSessionBankService.configuredBaseURL()) {
        self.session = session
        self.baseURL = baseURL
    }

    /// Reads `API_BASE_URL` from `Bundle.main`'s Info.plist (wired by
    /// `project.yml` → `Config/Info.plist` → the `Config/Secrets*.xcconfig`
    /// pair, which always supplies a value — the committed
    /// `Secrets.example.xcconfig` default if nothing else). A missing or
    /// malformed value means the build itself is broken (not a runtime
    /// state a real user can hit), so this fails loudly rather than
    /// silently falling back to a literal host — keeping every host name
    /// out of Swift source, per the brief's "never a literal in source"
    /// requirement (§5 / §6).
    static func configuredBaseURL() -> URL {
        guard
            let url = validatedBaseURL(from: Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String)
        else {
            preconditionFailure(
                "API_BASE_URL is missing, empty, or not an absolute http(s) URL in Info.plist. "
                + "A bare `//` starts a comment in xcconfig, so `API_BASE_URL = http://host` "
                + "silently truncates to `http:` unless the `://` is written `:/$()/`. "
                + "Check Config/Secrets.local.xcconfig / Config/Secrets.example.xcconfig "
                + "and re-run `xcodegen generate`."
            )
        }
        return url
    }

    /// Validates a raw `API_BASE_URL` value, returning `nil` when it cannot
    /// serve as a request base. `URL(string:)` alone is too weak a gate
    /// here: `Config/Secrets.example.xcconfig` documents that a bare `//`
    /// starts a comment in xcconfig, so `API_BASE_URL = http://localhost:3000`
    /// written without the `:/$()/` trick truncates to `http:` — which
    /// `URL(string:)` happily accepts, so the loud failure above would never
    /// fire and every request would instead fail later with an opaque
    /// bad-URL error pointing nowhere near the xcconfig. Requiring an
    /// http(s) scheme *and* a non-empty host catches that truncation, and
    /// the empty-string case catches a config file that was never applied.
    ///
    /// Separate from `configuredBaseURL()` (and not `private`) so the rule
    /// is directly testable without a `Bundle.main` or a trap — see
    /// `Tests/BankServiceTests.swift`.
    static func validatedBaseURL(from raw: String?) -> URL? {
        guard
            let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines),
            !trimmed.isEmpty,
            let url = URL(string: trimmed),
            let scheme = url.scheme?.lowercased(),
            scheme == "http" || scheme == "https",
            let host = url.host,
            !host.isEmpty
        else {
            return nil
        }
        return url
    }

    func login(username: String, password: String) async throws -> LoginResponse {
        var request = URLRequest(url: baseURL.appendingPathComponent("api/login"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try BankJSONCoding.makeEncoder()
            .encode(LoginRequest(username: username, password: password))

        let (data, response) = try await session.data(for: request)
        try Self.validate(response: response, data: data)
        return try BankJSONCoding.makeDecoder().decode(LoginResponse.self, from: data)
    }

    func fetchHomeData(token: String) async throws -> HomeResponse {
        var request = URLRequest(url: baseURL.appendingPathComponent("api/home"))
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await session.data(for: request)
        try Self.validate(response: response, data: data)
        return try BankJSONCoding.makeDecoder().decode(HomeResponse.self, from: data)
    }

    private static func validate(response: URLResponse, data: Data) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw BankServiceError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            let message = try? BankJSONCoding.makeDecoder().decode(ModelErrorResponse.self, from: data).error
            throw BankServiceError.server(statusCode: httpResponse.statusCode, message: message)
        }
    }
}
