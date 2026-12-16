import XCTest
@testable import MBQuickDemoiOSClient

/// Proves two things: (1) `BankService` is a genuinely swappable protocol —
/// a fake conformance satisfies any caller with zero networking; and (2)
/// `URLSessionBankService` builds requests against the injected base URL
/// and decodes responses correctly, using a `URLProtocol` stub instead of
/// a real network call (Foundation + XCTest only — no third-party
/// dependency).
final class BankServiceTests: XCTestCase {

    /// `StubURLProtocol.requestHandler` is static and `canInit` returns
    /// `true` for every request, so a handler left behind by one test would
    /// answer the next one's request — surfacing as a baffling decode error
    /// rather than "no handler". Clearing it between tests keeps the
    /// isolation honest.
    override func tearDown() {
        StubURLProtocol.requestHandler = nil
        super.tearDown()
    }

    // MARK: - Protocol substitutability

    private struct FakeBankService: BankService {
        func login(username: String, password: String) async throws -> LoginResponse {
            LoginResponse(token: "fake-token", customerId: "cust-1002", firstName: "Bankuser")
        }

        func fetchHomeData(token: String) async throws -> HomeResponse {
            HomeResponse(
                customer: Customer(
                    customerId: "cust-1002",
                    firstName: "Bankuser",
                    lastName: "One",
                    phoneNumber: "+1-647-555-0198",
                    authProvider: "Okta"
                ),
                accounts: [],
                recentTransactions: []
            )
        }
    }

    func test_fakeBankService_satisfiesTheProtocol() async throws {
        let service: BankService = FakeBankService()

        let login = try await service.login(username: "bankuser.one@acmebank.com", password: "Password123")
        XCTAssertEqual(login.token, "fake-token")

        let home = try await service.fetchHomeData(token: login.token)
        XCTAssertEqual(home.customer.customerId, "cust-1002")
    }

    // MARK: - URLSessionBankService request construction + decoding

    private func makeStubbedSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    func test_login_postsToConfiguredBaseURL_andDecodesResponse() async throws {
        let baseURL = URL(string: "https://stub.example.com")!
        var capturedRequest: URLRequest?
        var capturedBody: Data?

        StubURLProtocol.requestHandler = { request in
            capturedRequest = request
            // Must be drained here, while the request is in flight:
            // `URLProtocol` hands over the body as `httpBodyStream`, leaving
            // `httpBody` nil even though the service set it.
            capturedBody = drainedBody(of: request)
            let json = Data("""
            {"token": "mock-token-cust-1002", "customerId": "cust-1002", "firstName": "Bankuser"}
            """.utf8)
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, json)
        }

        let service = URLSessionBankService(session: makeStubbedSession(), baseURL: baseURL)
        let result = try await service.login(username: "bankuser.one@acmebank.com", password: "Password123")

        XCTAssertEqual(result.token, "mock-token-cust-1002")
        XCTAssertEqual(result.customerId, "cust-1002")
        XCTAssertEqual(capturedRequest?.url, baseURL.appendingPathComponent("api/login"))
        XCTAssertEqual(capturedRequest?.httpMethod, "POST")
        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "Content-Type"), "application/json")

        // The one cross-tier *request* DTO this app sends: assert the encoded
        // body field-for-field against the contract's `LoginRequest` example
        // so a renamed field (`user` vs `username`) can't pass silently.
        let body = try XCTUnwrap(capturedBody, "URLProtocol exposes the body via httpBodyStream, not httpBody")
        let decoded = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: String])
        XCTAssertEqual(decoded, [
            "username": "bankuser.one@acmebank.com",
            "password": "Password123"
        ])
    }

    // MARK: - Base URL validation

    /// `URL(string:)` alone accepts `"http:"`, which is exactly what the
    /// xcconfig `//`-comment footgun produces from an un-escaped
    /// `http://localhost:3000` — so the guard has to look at scheme + host.
    func test_validatedBaseURL_rejectsXcconfigTruncatedAndUnusableValues() {
        XCTAssertNotNil(URL(string: "http:"), "precondition: the weak gate accepts the truncated value")

        XCTAssertNil(URLSessionBankService.validatedBaseURL(from: "http:"))
        XCTAssertNil(URLSessionBankService.validatedBaseURL(from: "https:"))
        XCTAssertNil(URLSessionBankService.validatedBaseURL(from: ""))
        XCTAssertNil(URLSessionBankService.validatedBaseURL(from: "   "))
        XCTAssertNil(URLSessionBankService.validatedBaseURL(from: nil))
        XCTAssertNil(URLSessionBankService.validatedBaseURL(from: "localhost:3000"))
        XCTAssertNil(URLSessionBankService.validatedBaseURL(from: "ftp://localhost:3000"))
    }

    func test_validatedBaseURL_acceptsTheConfiguredLocalDefaultAndHostedURLs() {
        XCTAssertEqual(
            URLSessionBankService.validatedBaseURL(from: "http://localhost:3000"),
            URL(string: "http://localhost:3000")
        )
        XCTAssertEqual(
            URLSessionBankService.validatedBaseURL(from: "https://acme-demo.example.com"),
            URL(string: "https://acme-demo.example.com")
        )
    }

    func test_fetchHomeData_sendsBearerToken_andDecodesDateOnlyAndMoneyFields() async throws {
        let baseURL = URL(string: "https://stub.example.com")!
        var capturedRequest: URLRequest?

        StubURLProtocol.requestHandler = { request in
            capturedRequest = request
            let json = Data("""
            {
              "customer": {"customerId": "cust-1002", "firstName": "Bankuser", "lastName": "One", "phoneNumber": "+1-647-555-0198", "authProvider": "Okta"},
              "accounts": [],
              "recentTransactions": [
                {"transactionId": "txn-105", "description": "Toronto Hydro", "amount": -148.22, "postedDate": "2024-05-20"}
              ]
            }
            """.utf8)
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (response, json)
        }

        let service = URLSessionBankService(session: makeStubbedSession(), baseURL: baseURL)
        let home = try await service.fetchHomeData(token: "mock-token-cust-1002")

        XCTAssertEqual(capturedRequest?.url, baseURL.appendingPathComponent("api/home"))
        XCTAssertEqual(capturedRequest?.httpMethod, "GET")
        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "Authorization"), "Bearer mock-token-cust-1002")
        XCTAssertEqual(home.recentTransactions.first?.amount ?? 0, -148.22, accuracy: 0.001)
    }

    func test_nonSuccessStatus_throwsServerErrorWithDecodedMessage() async throws {
        StubURLProtocol.requestHandler = { request in
            let json = Data("""
            {"error": "Incorrect username or password."}
            """.utf8)
            let response = HTTPURLResponse(url: request.url!, statusCode: 401, httpVersion: nil, headerFields: nil)!
            return (response, json)
        }

        let service = URLSessionBankService(
            session: makeStubbedSession(),
            baseURL: URL(string: "https://stub.example.com")!
        )

        do {
            _ = try await service.login(username: "bankuser.one@acmebank.com", password: "wrong")
            XCTFail("Expected BankServiceError.server to be thrown")
        } catch BankServiceError.server(let statusCode, let message) {
            XCTAssertEqual(statusCode, 401)
            XCTAssertEqual(message, "Incorrect username or password.")
        }
    }
}

/// Reads a request's body regardless of which of the two places Foundation
/// put it. `URLProtocol` re-packages an outgoing `httpBody` as an
/// `httpBodyStream` before handing the request to the protocol subclass, so
/// `request.httpBody` is `nil` inside the stub even when the service set
/// it; the stream has to be opened and drained instead.
private func drainedBody(of request: URLRequest) -> Data? {
    if let body = request.httpBody { return body }
    guard let stream = request.httpBodyStream else { return nil }

    stream.open()
    defer { stream.close() }

    let bufferSize = 1024
    var buffer = [UInt8](repeating: 0, count: bufferSize)
    var data = Data()
    while stream.hasBytesAvailable {
        let read = stream.read(&buffer, maxLength: bufferSize)
        if read <= 0 { break }
        data.append(contentsOf: buffer[0..<read])
    }
    return data.isEmpty ? nil : data
}

/// Minimal `URLProtocol` stub — Foundation only, no third-party dependency
/// — that intercepts every request on a session configured with it and
/// returns the handler's canned response instead of hitting the network.
private final class StubURLProtocol: URLProtocol {
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let handler = StubURLProtocol.requestHandler else {
            client?.urlProtocol(self, didFailWithError: URLError(.unknown))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
