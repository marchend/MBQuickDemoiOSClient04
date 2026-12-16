import XCTest
@testable import MBQuickDemoiOSClient

/// Covers the raw-value -> display-name mapping for all four
/// `Account.ModelType` cases (brief §4.2/§5.2).
final class AccountTypeTests: XCTestCase {
    func test_chequing_displayName() {
        XCTAssertEqual(AccountType.chequing.displayName, "Chequing")
    }

    func test_savings_displayName() {
        XCTAssertEqual(AccountType.savings.displayName, "Savings")
    }

    func test_credit_displayName() {
        XCTAssertEqual(AccountType.credit.displayName, "Credit Card")
    }

    func test_investment_displayName() {
        XCTAssertEqual(AccountType.investment.displayName, "Investment")
    }

    func test_accountType_isTheGeneratedAccountModelType() {
        // `AccountType` must be the generated contract's own enum, never a
        // parallel definition — see `Sources/Models/AccountType.swift`.
        XCTAssertEqual(Account.ModelType.allCases.map(\.rawValue), [
            "CHEQUING", "SAVINGS", "CREDIT", "INVESTMENT",
        ])
    }
}
