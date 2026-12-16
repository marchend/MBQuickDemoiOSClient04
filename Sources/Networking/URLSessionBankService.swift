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
            let raw = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String,
            let url = URL(string: raw)
        else {
            preconditionFailure(
                "API_BASE_URL is missing or not a valid URL in Info.plist. "
                + "Check Config/Secrets.local.xcconfig / Config/Secrets.example.xcconfig "
                + "and re-run `xcodegen generate`."
            )
        }
        return url
    }

    func login(username: String, password: String) async throws -> LoginResponse {
        var request = URLRequest(url: baseURL.appendingPathComponent("api/login"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(LoginRequest(username: username, password: password))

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
            let message = try? JSONDecoder().decode(ModelErrorResponse.self, from: data).error
            throw BankServiceError.server(statusCode: httpResponse.statusCode, message: message)
        }
    }
}
