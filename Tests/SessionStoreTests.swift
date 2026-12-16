import XCTest
@testable import MBQuickDemoiOSClient

/// Locks the three state transitions `SessionStore` owns — the type that
/// holds the bearer token for the process lifetime. In particular
/// `signOut()` must clear **all three** fields, not just `token`: leaving a
/// stale `customerId`/`firstName` behind would let the Landing screen keep
/// rendering a signed-out customer's name.
@MainActor
final class SessionStoreTests: XCTestCase {

    func test_newStore_isNotAuthenticatedAndHoldsNothing() {
        let store = SessionStore()

        XCTAssertFalse(store.isAuthenticated)
        XCTAssertNil(store.token)
        XCTAssertNil(store.customerId)
        XCTAssertNil(store.firstName)
    }

    func test_start_recordsTheLoginResultAndAuthenticates() {
        let store = SessionStore()

        store.start(token: "mock-token-cust-1002", customerId: "cust-1002", firstName: "Bankuser")

        XCTAssertTrue(store.isAuthenticated)
        XCTAssertEqual(store.token, "mock-token-cust-1002")
        XCTAssertEqual(store.customerId, "cust-1002")
        XCTAssertEqual(store.firstName, "Bankuser")
    }

    func test_signOut_clearsAllThreeFields() {
        let store = SessionStore()
        store.start(token: "mock-token-cust-1002", customerId: "cust-1002", firstName: "Bankuser")

        store.signOut()

        XCTAssertFalse(store.isAuthenticated)
        XCTAssertNil(store.token)
        XCTAssertNil(store.customerId)
        XCTAssertNil(store.firstName)
    }

    func test_startAfterSignOut_restoresAFullSession() {
        let store = SessionStore()
        store.start(token: "first-token", customerId: "cust-1001", firstName: "Someone")
        store.signOut()

        store.start(token: "mock-token-cust-1002", customerId: "cust-1002", firstName: "Bankuser")

        XCTAssertTrue(store.isAuthenticated)
        XCTAssertEqual(store.token, "mock-token-cust-1002")
        XCTAssertEqual(store.customerId, "cust-1002")
        XCTAssertEqual(store.firstName, "Bankuser")
    }
}
