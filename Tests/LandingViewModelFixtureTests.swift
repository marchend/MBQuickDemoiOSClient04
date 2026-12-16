import XCTest
@testable import MBQuickDemoiOSClient

/// Asserts `LandingViewModel.preview`'s fixture model matches the
/// ticket's exact sample data — customer, 4 accounts, 5 transactions —
/// including array order, not just membership.
final class LandingViewModelFixtureTests: XCTestCase {
    @MainActor
    func test_customer_matchesTicketSampleData() {
        let customer = LandingViewModel.preview.customer

        XCTAssertEqual(customer.customerId, "cust-1002")
        XCTAssertEqual(customer.firstName, "Bankuser")
        XCTAssertEqual(customer.lastName, "One")
        XCTAssertEqual(customer.phoneNumber, "+1-647-555-0198")
        XCTAssertEqual(customer.authProvider, "Okta")
    }

    @MainActor
    func test_accounts_matchTicketSampleData_inOrder() {
        let accounts = LandingViewModel.preview.accounts

        XCTAssertEqual(accounts.count, 4)
        XCTAssertEqual(accounts.map(\.type), [.chequing, .savings, .credit, .investment])
        XCTAssertEqual(accounts.map(\.maskedNumber), ["3310", "7765", "4490", "8821"])
        XCTAssertEqual(accounts.map(\.currencyCode), ["USD", "USD", "USD", "USD"])

        let expectedBalances: [Double] = [1542.88, 6120.00, -243.10, 23410.55]
        let expectedAvailable: [Double] = [1542.88, 6120.00, 4756.90, 23410.55]
        for (index, account) in accounts.enumerated() {
            XCTAssertEqual(account.balance, expectedBalances[index], accuracy: 0.001, "balance at index \(index)")
            XCTAssertEqual(account.availableBalance, expectedAvailable[index], accuracy: 0.001, "availableBalance at index \(index)")
        }
    }

    @MainActor
    func test_transactions_matchTicketSampleData_inOrder() {
        let transactions = LandingViewModel.preview.transactions

        XCTAssertEqual(transactions.count, 5)
        XCTAssertEqual(transactions.map(\.description), [
            "Toronto Hydro",
            "Payroll - Acme Corp",
            "Loblaws",
            "Tim Hortons",
            "Transfer to Savings",
        ])

        let expectedAmounts: [Double] = [-148.22, 2750.00, -86.43, -4.75, -500.00]
        for (index, transaction) in transactions.enumerated() {
            XCTAssertEqual(transaction.amount, expectedAmounts[index], accuracy: 0.001, "amount at index \(index)")
        }

        XCTAssertEqual(
            transactions.map { DateFormatting.string(for: $0.postedDate) },
            ["May 20, 2024", "May 17, 2024", "May 15, 2024", "May 14, 2024", "May 10, 2024"]
        )
    }
}
