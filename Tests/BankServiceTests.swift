import XCTest
@testable import MBQuickDemoiOSClient

/// Proves two things: (1) `BankService` is a genuinely swappable protocol —
/// a fake conformance satisfies any caller with zero networking; and (2)
/// `URLSessionBankService` builds requests against the injected base URL
/// and decodes responses correctly, using a `URLProtocol` stub instead of
/// a real network call (Foundation + XCTest only — no third-party
/// dependency).
final class BankServiceTests: XCTestCase {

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

        StubURLProtocol.requestHandler = { request in
            capturedRequest = request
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
