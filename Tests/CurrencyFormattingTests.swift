import XCTest
import SwiftUI
import UIKit
@testable import MBQuickDemoiOSClient

/// Covers sign (true minus sign vs. hyphen, explicit `+`), masked account
/// numbers, the credit-card "available" substitution vs. currency code,
/// and `moneyTextColor` equality across signs — all asserted against the
/// ticket's exact literal sample figures, never just a round-trip.
final class CurrencyFormattingTests: XCTestCase {
    // MARK: - True minus sign vs. hyphen (transaction amounts)

    func test_transactionAmountString_negative_usesTrueMinusSign_notHyphen() {
        let result = CurrencyFormatting.transactionAmountString(for: -148.22)

        XCTAssertEqual(result, "\u{2212}$148.22")
        XCTAssertTrue(result.contains("\u{2212}"))
        XCTAssertFalse(result.contains("-"), "must never contain the ASCII hyphen-minus")
    }

    func test_transactionAmountString_positive_usesExplicitPlusSign() {
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: 2750.00), "+$2,750.00")
    }

    func test_transactionAmountString_matchesAllFiveTicketSampleTransactions() {
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: -148.22), "\u{2212}$148.22")
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: 2750.00), "+$2,750.00")
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: -86.43), "\u{2212}$86.43")
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: -4.75), "\u{2212}$4.75")
        XCTAssertEqual(CurrencyFormatting.transactionAmountString(for: -500.00), "\u{2212}$500.00")
    }

    // MARK: - Account balance sign (minus-only-when-negative, never a bare "+")

    func test_accountBalanceString_negative_usesTrueMinusSign() {
        let result = CurrencyFormatting.accountBalanceString(for: -243.10)

        XCTAssertEqual(result, "\u{2212}$243.10")
        XCTAssertFalse(result.contains("-"))
    }

    func test_accountBalanceString_positive_hasNoSignPrefix() {
        let result = CurrencyFormatting.accountBalanceString(for: 1542.88)

        XCTAssertEqual(result, "$1,542.88")
        XCTAssertFalse(result.hasPrefix("+"))
        XCTAssertFalse(result.contains("\u{2212}"))
    }

    // MARK: - Masked account numbers

    func test_maskedAccountNumber_matchesAllFourTicketSampleAccounts() {
        XCTAssertEqual(CurrencyFormatting.maskedAccountNumber("3310"), "\u{2022}\u{2022}\u{2022}\u{2022} 3310")
        XCTAssertEqual(CurrencyFormatting.maskedAccountNumber("7765"), "\u{2022}\u{2022}\u{2022}\u{2022} 7765")
        XCTAssertEqual(CurrencyFormatting.maskedAccountNumber("4490"), "\u{2022}\u{2022}\u{2022}\u{2022} 4490")
        XCTAssertEqual(CurrencyFormatting.maskedAccountNumber("8821"), "\u{2022}\u{2022}\u{2022}\u{2022} 8821")
    }

    // MARK: - Credit-card "available" vs. currency code

    private let creditAccount = HomeResponse.landingFixture.accounts[2] // Cashback Mastercard, CREDIT
    private let chequingAccount = HomeResponse.landingFixture.accounts[0] // Everyday Chequing

    func test_secondaryLine_creditAccount_showsAvailableBalance_notCurrencyCode() {
        XCTAssertEqual(creditAccount.type, .credit)

        let result = CurrencyFormatting.secondaryLine(for: creditAccount)

        XCTAssertEqual(result, "$4,756.90 available")
        XCTAssertFalse(result.contains("USD"))
    }

    func test_secondaryLine_nonCreditAccount_showsCurrencyCode_notAvailableBalance() {
        XCTAssertNotEqual(chequingAccount.type, .credit)

        let result = CurrencyFormatting.secondaryLine(for: chequingAccount)

        XCTAssertEqual(result, "USD")
        XCTAssertFalse(result.contains("available"))
    }

    // MARK: - moneyTextColor: identical regardless of sign (AC9)

    func test_moneyTextColor_isIdenticalForPositiveAndNegativeAmounts() {
        let positive = components(of: CurrencyFormatting.moneyTextColor(for: 2750.00))
        let negative = components(of: CurrencyFormatting.moneyTextColor(for: -148.22))

        XCTAssertEqual(positive.red, negative.red, accuracy: 0.001)
        XCTAssertEqual(positive.green, negative.green, accuracy: 0.001)
        XCTAssertEqual(positive.blue, negative.blue, accuracy: 0.001)
    }

    func test_moneyTextColor_isTheTextPrimaryHex() {
        assertColorMatchesHex(
            CurrencyFormatting.moneyTextColor(for: 0),
            hexRed: 0x11,
            hexGreen: 0x18,
            hexBlue: 0x27
        )
    }
}
