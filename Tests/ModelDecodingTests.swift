import XCTest
@testable import MBQuickDemoiOSClient

/// Decodes the exact `GET /api/home` example from
/// `contracts/acme-mock-backend-login-v1.openapi.yaml` (the
/// `acme-mock-backend-home-v1` contract) — captured from the published
/// contract, not an invented shape — so this test fails if a field name or
/// the date-only decoding strategy drifts from what the mock backend
/// actually returns.
final class ModelDecodingTests: XCTestCase {
    private let fixture = """
    {
      "customer": {
        "customerId": "cust-1002",
        "firstName": "Bankuser",
        "lastName": "One",
        "phoneNumber": "+1-647-555-0198",
        "authProvider": "Okta"
      },
      "accounts": [
        {
          "accountId": "acct-11",
          "name": "Everyday Chequing",
          "type": "CHEQUING",
          "maskedNumber": "3310",
          "balance": 1542.88,
          "availableBalance": 1542.88,
          "currencyCode": "USD"
        },
        {
          "accountId": "acct-12",
          "name": "Rainy Day Savings",
          "type": "SAVINGS",
          "maskedNumber": "7765",
          "balance": 6120.00,
          "availableBalance": 6120.00,
          "currencyCode": "USD"
        },
        {
          "accountId": "acct-13",
          "name": "Cashback Mastercard",
          "type": "CREDIT",
          "maskedNumber": "4490",
          "balance": -243.10,
          "availableBalance": 4756.90,
          "currencyCode": "USD"
        },
        {
          "accountId": "acct-14",
          "name": "TFSA Investment",
          "type": "INVESTMENT",
          "maskedNumber": "8821",
          "balance": 23410.55,
          "availableBalance": 23410.55,
          "currencyCode": "USD"
        }
      ],
      "recentTransactions": [
        {
          "transactionId": "txn-105",
          "description": "Toronto Hydro",
          "amount": -148.22,
          "postedDate": "2024-05-20"
        },
        {
          "transactionId": "txn-104",
          "description": "Payroll - Acme Corp",
          "amount": 2750.00,
          "postedDate": "2024-05-17"
        },
        {
          "transactionId": "txn-103",
          "description": "Loblaws",
          "amount": -86.43,
          "postedDate": "2024-05-15"
        },
        {
          "transactionId": "txn-102",
          "description": "Tim Hortons",
          "amount": -4.75,
          "postedDate": "2024-05-14"
        },
        {
          "transactionId": "txn-101",
          "description": "Transfer to Savings",
          "amount": -500.00,
          "postedDate": "2024-05-10"
        }
      ]
    }
    """.data(using: .utf8)!

    func test_decodesHomeResponse_withExpectedFieldsAndTypes() throws {
        let home = try BankJSONCoding.makeDecoder().decode(HomeResponse.self, from: fixture)

        XCTAssertEqual(home.customer.customerId, "cust-1002")
        XCTAssertEqual(home.customer.firstName, "Bankuser")
        XCTAssertEqual(home.customer.authProvider, "Okta")

        XCTAssertEqual(home.accounts.count, 4)
        XCTAssertEqual(home.accounts[0].type, .chequing)
        XCTAssertEqual(home.accounts[1].type, .savings)
        XCTAssertEqual(home.accounts[2].type, .credit)
        XCTAssertEqual(home.accounts[3].type, .investment)

        XCTAssertEqual(home.recentTransactions.count, 5)
        // Array ordering is preserved as received (most-recent-first), not
        // re-sorted by the decoder.
        XCTAssertEqual(home.recentTransactions.map(\.transactionId), [
            "txn-105", "txn-104", "txn-103", "txn-102", "txn-101",
        ])
    }

    func test_money_decodesAsNumeric_notString() throws {
        let home = try BankJSONCoding.makeDecoder().decode(HomeResponse.self, from: fixture)

        // `Account.balance`/`availableBalance` and `Transaction.amount` are
        // `Double` on the generated types — a numeric type, never a string.
        XCTAssertEqual(home.accounts[2].balance, -243.10, accuracy: 0.001)
        XCTAssertEqual(home.accounts[2].availableBalance, 4756.90, accuracy: 0.001)
        XCTAssertEqual(home.recentTransactions[0].amount, -148.22, accuracy: 0.001)
        XCTAssertEqual(home.recentTransactions[1].amount, 2750.00, accuracy: 0.001)
    }

    func test_postedDate_decodesAsDateOnly_noTimeComponentAndNoTimezoneDrift() throws {
        let home = try BankJSONCoding.makeDecoder().decode(HomeResponse.self, from: fixture)

        var utcCalendar = Calendar(identifier: .iso8601)
        utcCalendar.timeZone = TimeZone(secondsFromGMT: 0)!

        let components = utcCalendar.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: home.recentTransactions[0].postedDate
        )

        XCTAssertEqual(components.year, 2024)
        XCTAssertEqual(components.month, 5)
        XCTAssertEqual(components.day, 20)
        XCTAssertEqual(components.hour, 0)
        XCTAssertEqual(components.minute, 0)
        XCTAssertEqual(components.second, 0)
    }
}
